#property strict

#define EA_BUILD_TAG "2026-03-18_1502-live-verify"

input double RiskPercent = 0.50;
input int FastEMA = 20;
input int SlowEMA = 50;
input int TrendTF = PERIOD_H1;
input int EntryTF = PERIOD_M15;
input int ATRPeriod = 14;
input double StopATRMult = 1.5;
input double TakeProfitRR = 2.2;
input double BreakEvenRR = 1.0;
input double BreakEvenLockRR = 0.15;
input double RRStage2 = 1.5;
input double RRStage2LockRR = 0.50;
input double RRStage3 = 2.0;
input double RRStage3LockRR = 1.00;
input double TrailStartRR = 1.5;
input bool EnableWinnerTakeProfitExtension = true;
input double WinnerExtensionTriggerRR = 2.3;
input double WinnerExtendedTakeProfitRR = 3.5;
input bool AllowPartialClose = false;
input double PartialLotMultiplier = 2.0;
input bool UseExitOnEMAFailure = true;
input double MinRRForEMAFailure = 0.90;
input int MinBarsForExit = 12;
input double MinEMADelta = 0.03;
input double MinRRForEMAFailureBear = 0.80;
input int MinBarsForExitBear = 10;
input double MinEMADeltaBear = 0.025;
input double TrailATRMult = 1.2;
input int Slippage = 30;
input int MagicNumber = 26031701;
input bool OneTradeAtATime = true;
input bool UseSessionFilter = true;
input bool UseSplitSessionWindows = true;
input int SessionStartHourUTC = 7;
input int SessionEndHourUTC = 17;
input bool UseLondonSession = true;
input int LondonSessionStartHourUTC = 7;
input int LondonSessionEndHourUTC = 11;
input bool UseNewYorkSession = true;
input int NewYorkSessionStartHourUTC = 12;
input int NewYorkSessionEndHourUTC = 17;
input bool AvoidFridayLateSession = true;
input int FridaySessionCutoffHourUTC = 16;
input bool UseSpreadFilter = true;
input double MaxSpreadPoints = 450;
input bool UseCandleConfirmation = true;
input double PullbackToleranceATR = 0.35;
input bool RequireStrongTrend = true;
input double MinEMAGapATR = 0.20;
input bool RequireEMASlope = true;
input double MinSlopeATR = 0.05;
input bool RequirePriceOnEntrySide = true;
input double MinBodyATR = 0.20;
input double MinBreakoutATR = 0.05;
input double MaxEntryDistanceFromEMAATR = 0.60;
input double MaxWickToBodyRatio = 1.80;
input int SignalLookbackBars = 2;
input int CooldownBarsAfterExit = 2;
input bool UseVolatilityRegimeFilter = true;
input int VolatilityBaselineLookback = 20;
input double MinATRRatioToBaseline = 0.85;
input double MinATRRatioToBaselineBear = 0.65;
input double BearATRRelaxation = 0.05;
input double MaxATRRatioToBaseline = 1.80;
input bool UseADXFilter = true;
input int ADXPeriod = 14;
input double MinADXTrendStrength = 22.0;
input double MinADXTrendStrengthBear = 18.0;
input double ADXRelaxationBear = 0.0;
input bool EnableDebugLogs = true;

static datetime lastBarTime = 0;
static datetime lastClosedTradeTime = 0;
static double partialActivationLot = 0;
static bool startupContextLogged = false;
static double lastATRRatio = 0;
static bool lastATRRatioValid = false;

void DebugLog(string message)
{
   if(EnableDebugLogs)
      Print("[RobiTrendEA] ", message);
}

string BuildFingerprint()
{
   string sessionDescriptor = "sessionUTC=" + IntegerToString(SessionStartHourUTC) + "-" + IntegerToString(SessionEndHourUTC);
   if(UseSplitSessionWindows)
   {
      sessionDescriptor = "sessionSplit="
         + IntegerToString(UseLondonSession) + ":" + IntegerToString(LondonSessionStartHourUTC) + "-" + IntegerToString(LondonSessionEndHourUTC)
         + "," + IntegerToString(UseNewYorkSession) + ":" + IntegerToString(NewYorkSessionStartHourUTC) + "-" + IntegerToString(NewYorkSessionEndHourUTC)
         + ",friCutoff=" + IntegerToString(AvoidFridayLateSession) + ":" + IntegerToString(FridaySessionCutoffHourUTC);
   }

   return "build=" + EA_BUILD_TAG
      + ", symbol=" + Symbol()
      + ", trendTF=" + IntegerToString(TrendTF)
      + ", entryTF=" + IntegerToString(EntryTF)
      + ", magic=" + IntegerToString(MagicNumber)
      + ", " + sessionDescriptor
      + ", emaFailure=" + IntegerToString(UseExitOnEMAFailure)
      + ", emaFailureMinRR=" + DoubleToStr(MinRRForEMAFailure, 2)
      + ", emaFailureMinRRBear=" + DoubleToStr(MinRRForEMAFailureBear, 2)
      + ", emaFailureMinBars=" + IntegerToString(MinBarsForExit)
      + ", emaFailureMinBarsBear=" + IntegerToString(MinBarsForExitBear)
      + ", emaFailureMinDelta=" + DoubleToStr(MinEMADelta, Digits + 2)
      + ", emaFailureMinDeltaBear=" + DoubleToStr(MinEMADeltaBear, Digits + 2)
      + ", minADX=" + DoubleToStr(MinADXTrendStrength, 2)
      + ", minADXBear=" + DoubleToStr(MinADXTrendStrengthBear, 2)
      + ", bearATRRelax=" + DoubleToStr(BearATRRelaxation, 2);
}

int OnInit()
{
   lastBarTime = iTime(Symbol(), EntryTF, 0);
   startupContextLogged = false;

   double minLot = MarketInfo(Symbol(), MODE_MINLOT);
   if(minLot > 0)
      partialActivationLot = NormalizeLot(minLot * PartialLotMultiplier);
   else
      partialActivationLot = 0;

   string partialState = AllowPartialClose ? "enabled" : "disabled";
   if(partialActivationLot > 0)
      DebugLog("Partial close " + partialState + ": order >= " + DoubleToStr(partialActivationLot, 2) + " lots.");
   else
      DebugLog("Partial close " + partialState + ": broker min lot unknown.");

   if(EnableWinnerTakeProfitExtension)
   {
      DebugLog("Winner TP extension active: triggerRR=" + DoubleToStr(WinnerExtensionTriggerRR, 2) + ", targetRR=" + DoubleToStr(WinnerExtendedTakeProfitRR, 2));
      if(WinnerExtendedTakeProfitRR <= WinnerExtensionTriggerRR)
         DebugLog("Warning: Winner TP target <= triggerRR; extension will never fire.");
   }
   else
   {
      DebugLog("Winner TP extension disabled.");
   }

   DebugLog("Init complete. " + BuildFingerprint() + ". Waiting for next new bar before evaluating entries.");
   return(INIT_SUCCEEDED);
}

bool IsNewBar()
{
   datetime t = iTime(Symbol(), EntryTF, 0);
   if(t != lastBarTime)
   {
      lastBarTime = t;
      return true;
   }
   return false;
}

int BarsSinceEntry(datetime openTime)
{
   int periodSec = PeriodSeconds(EntryTF);
   if(openTime <= 0 || periodSec <= 0)
      return 0;
   datetime now = TimeCurrent();
   if(now <= openTime)
      return 0;
   return MathMax(0, (int)((now - openTime) / periodSec));
}

bool IsHourInsideWindow(int hourUTC, int startHourUTC, int endHourUTC)
{
   if(startHourUTC == endHourUTC)
      return true;
   if(startHourUTC < endHourUTC)
      return (hourUTC >= startHourUTC && hourUTC < endHourUTC);
   return (hourUTC >= startHourUTC || hourUTC < endHourUTC);
}

string CurrentSessionLabel()
{
   if(!UseSessionFilter)
      return "disabled";

   datetime nowGMT = TimeGMT();
   int dayOfWeek = TimeDayOfWeek(nowGMT);
   int hourUTC = TimeHour(nowGMT);

   if(dayOfWeek == 0 || dayOfWeek == 6)
      return "weekend";
   if(AvoidFridayLateSession && dayOfWeek == 5 && hourUTC >= FridaySessionCutoffHourUTC)
      return "friday-cutoff";

   if(!UseSplitSessionWindows)
      return IsHourInsideWindow(hourUTC, SessionStartHourUTC, SessionEndHourUTC) ? "legacy" : "closed";

   if(UseLondonSession && IsHourInsideWindow(hourUTC, LondonSessionStartHourUTC, LondonSessionEndHourUTC))
      return "london";
   if(UseNewYorkSession && IsHourInsideWindow(hourUTC, NewYorkSessionStartHourUTC, NewYorkSessionEndHourUTC))
      return "newyork";

   return "closed";
}

bool InSession()
{
   if(!UseSessionFilter)
      return true;

   string sessionLabel = CurrentSessionLabel();
   return (sessionLabel == "legacy" || sessionLabel == "london" || sessionLabel == "newyork");
}

bool SpreadOK()
{
   if(!UseSpreadFilter) return true;
   RefreshRates();
   double spread = (Ask - Bid) / Point;
   bool ok = (spread <= MaxSpreadPoints);
   if(!ok)
      DebugLog("Spread filter blocked trade. Spread=" + DoubleToStr(spread, 1) + " points, max=" + DoubleToStr(MaxSpreadPoints, 1));
   return ok;
}

int CountOpenPositions()
{
   int count = 0;
   for(int i=OrdersTotal()-1; i>=0; i--)
   {
      if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
      {
         if(OrderSymbol() == Symbol() && OrderMagicNumber() == MagicNumber)
            count++;
      }
   }
   return count;
}

double GetATR(int tf, int shift)
{
   return iATR(Symbol(), tf, ATRPeriod, shift);
}

double GetBrokerMinStopDistance()
{
   double stopLevelPoints = MarketInfo(Symbol(), MODE_STOPLEVEL);
   double freezeLevelPoints = MarketInfo(Symbol(), MODE_FREEZELEVEL);
   double bufferPoints = MathMax(stopLevelPoints, freezeLevelPoints) + 10;
   return bufferPoints * Point;
}

double EnforceEntrySLDistance(int orderType, double price, double stopLoss, double minStopDistance)
{
   if(minStopDistance <= 0)
      return stopLoss;

   if(orderType == OP_BUY)
   {
      double required = NormalizeDouble(price - minStopDistance, Digits);
      if(stopLoss > required)
      {
         DebugLog("Entry SL too tight for buy. adjusted from " + DoubleToStr(stopLoss, Digits + 2) + " to " + DoubleToStr(required, Digits + 2) + " (minDistance=" + DoubleToStr(minStopDistance, 2) + ")");
         return required;
      }
   }
   else if(orderType == OP_SELL)
   {
      double required = NormalizeDouble(price + minStopDistance, Digits);
      if(stopLoss < required)
      {
         DebugLog("Entry SL too tight for sell. adjusted from " + DoubleToStr(stopLoss, Digits + 2) + " to " + DoubleToStr(required, Digits + 2) + " (minDistance=" + DoubleToStr(minStopDistance, 2) + ")");
         return required;
      }
   }

   return stopLoss;
}

bool IsLotStepAligned(double lots)
{
   double lotStep = MarketInfo(Symbol(), MODE_LOTSTEP);
   if(lotStep <= 0)
      return false;
   double normalizedSteps = MathRound(lots / lotStep);
   double rebuilt = normalizedSteps * lotStep;
   return (MathAbs(rebuilt - lots) <= 0.00001);
}

bool IsPartialCloseLotValid(double closeLots)
{
   double minLot = MarketInfo(Symbol(), MODE_MINLOT);
   if(closeLots < minLot)
      return false;
   return IsLotStepAligned(closeLots);
}

bool CanPartialCloseLots(double orderLots, double closeLots)
{
   if(!AllowPartialClose)
      return false;

   double minLot = MarketInfo(Symbol(), MODE_MINLOT);
   if(minLot <= 0)
      return false;

   double threshold = partialActivationLot;
   if(threshold <= 0)
      threshold = NormalizeLot(minLot * PartialLotMultiplier);

   if(NormalizeLot(orderLots) < threshold)
      return false;

   double remainingLots = NormalizeLot(orderLots - closeLots);

   if(!IsPartialCloseLotValid(closeLots))
      return false;
   if(remainingLots < minLot)
      return false;
   if(!IsLotStepAligned(remainingLots))
      return false;
   return true;
}

bool HasOpenPositionCommentTag(string tag)
{
   for(int i=OrdersTotal()-1; i>=0; i--)
   {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol() || OrderMagicNumber() != MagicNumber)
         continue;
      if(StringFind(OrderComment(), tag, 0) >= 0)
         return true;
   }
   return false;
}

double NormalizeLot(double lots)
{
   double minLot = MarketInfo(Symbol(), MODE_MINLOT);
   double maxLot = MarketInfo(Symbol(), MODE_MAXLOT);
   double lotStep = MarketInfo(Symbol(), MODE_LOTSTEP);
   lots = MathMax(minLot, MathMin(maxLot, lots));
   lots = MathFloor(lots / lotStep) * lotStep;
   return NormalizeDouble(lots, 2);
}

double CalcLots(double stopDistancePrice)
{
   if(stopDistancePrice <= 0) return 0;
   double riskMoney = AccountBalance() * (RiskPercent / 100.0);
   double tickValue = MarketInfo(Symbol(), MODE_TICKVALUE);
   double tickSize = MarketInfo(Symbol(), MODE_TICKSIZE);
   if(tickValue <= 0 || tickSize <= 0) return 0;
   double valuePerPriceUnitPerLot = tickValue / tickSize;
   double lots = riskMoney / (stopDistancePrice * valuePerPriceUnitPerLot);
   return NormalizeLot(lots);
}

double CandleBody(int tf, int shift)
{
   return MathAbs(iClose(Symbol(), tf, shift) - iOpen(Symbol(), tf, shift));
}

double CandleRange(int tf, int shift)
{
   return iHigh(Symbol(), tf, shift) - iLow(Symbol(), tf, shift);
}

double AverageATR(int tf, int startShift, int lookback)
{
   if(lookback <= 0)
      return 0;

   double sum = 0;
   int count = 0;
   for(int i = startShift; i < startShift + lookback; i++)
   {
      double atr = GetATR(tf, i);
      if(atr <= 0)
         continue;
      sum += atr;
      count++;
   }

   if(count <= 0)
      return 0;
   return sum / count;
}

void CaptureVolatilityRatio()
{
   lastATRRatioValid = false;
   if(!UseVolatilityRegimeFilter)
      return;

   double currentATR = GetATR(TrendTF, 1);
   double baselineATR = AverageATR(TrendTF, 2, VolatilityBaselineLookback);
   if(currentATR <= 0 || baselineATR <= 0)
      return;

   lastATRRatio = currentATR / baselineATR;
   lastATRRatioValid = true;
}

bool VolatilityRegimeOKForDirection(bool isBear)
{
   if(!UseVolatilityRegimeFilter || !lastATRRatioValid)
      return true;

   double minRatio = isBear ? MathMax(0.0, MinATRRatioToBaselineBear - BearATRRelaxation) : MinATRRatioToBaseline;
   double maxRatio = MaxATRRatioToBaseline;
   bool ok = (lastATRRatio >= minRatio && lastATRRatio <= maxRatio);

   if(isBear)
   {
      if(ok)
         DebugLog("Volatility regime allowed bear trade. ATR ratio=" + DoubleToStr(lastATRRatio, 2) + ", allowed=" + DoubleToStr(minRatio, 2) + "-" + DoubleToStr(maxRatio, 2) + ", relax=" + DoubleToStr(BearATRRelaxation, 2));
      else
         DebugLog("Volatility regime blocked bear trade. ATR ratio=" + DoubleToStr(lastATRRatio, 2) + ", required>=" + DoubleToStr(minRatio, 2) + ", max=" + DoubleToStr(maxRatio, 2) + ", relax=" + DoubleToStr(BearATRRelaxation, 2));
   }
   else if(!ok)
   {
      DebugLog("Volatility regime blocked bull trade. ATR ratio=" + DoubleToStr(lastATRRatio, 2) + ", allowed=" + DoubleToStr(minRatio, 2) + "-" + DoubleToStr(maxRatio, 2));
   }

   return ok;
}

bool ADXTrendStrengthOK(bool isBear, double adxValue)
{
   if(!UseADXFilter)
      return true;

   if(adxValue <= 0)
      return true;

   double required = isBear ? MinADXTrendStrengthBear : MinADXTrendStrength;
   string label = isBear ? "bear" : "bull";
   if(adxValue >= required)
      return true;

   if(isBear && ADXRelaxationBear > 0)
   {
      double relaxedThreshold = MathMax(0.0, MinADXTrendStrengthBear - ADXRelaxationBear);
      if(adxValue >= relaxedThreshold)
      {
         DebugLog("ADX relaxation allowed bear trade. ADX=" + DoubleToStr(adxValue, 2)
                  + ", relaxedThreshold=" + DoubleToStr(relaxedThreshold, 2)
                  + ", baseMin=" + DoubleToStr(MinADXTrendStrengthBear, 2)
                  + ", relax=" + DoubleToStr(ADXRelaxationBear, 2));
         return true;
      }
   }

   DebugLog("ADX filter blocked " + label + " trade. ADX=" + DoubleToStr(adxValue, 2) + ", min=" + DoubleToStr(required, 2));
   return false;
}

bool HasCooldown()
{
   if(CooldownBarsAfterExit <= 0 || lastClosedTradeTime <= 0)
      return false;

   int barsSinceExit = iBarShift(Symbol(), EntryTF, lastClosedTradeTime, true);
   if(barsSinceExit >= 0 && barsSinceExit < CooldownBarsAfterExit)
   {
      DebugLog("Cooldown active. barsSinceExit=" + IntegerToString(barsSinceExit));
      return true;
   }
   return false;
}

void UpdateLastClosedTradeTime()
{
   datetime latest = lastClosedTradeTime;
   for(int i=OrdersHistoryTotal()-1; i>=0; i--)
   {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_HISTORY))
         continue;
      if(OrderSymbol() != Symbol() || OrderMagicNumber() != MagicNumber)
         continue;
      if(OrderCloseTime() > latest)
         latest = OrderCloseTime();
      break;
   }
   lastClosedTradeTime = latest;
}

bool BullTrend()
{
   double emaFast1 = iMA(Symbol(), TrendTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
   double emaFast2 = iMA(Symbol(), TrendTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 2);
   double emaSlow1 = iMA(Symbol(), TrendTF, SlowEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
   double close1 = iClose(Symbol(), TrendTF, 1);
   double atrTrend = GetATR(TrendTF, 1);
   double gap = emaFast1 - emaSlow1;
   double slope = emaFast1 - emaFast2;

   if(emaFast1 <= emaSlow1 || close1 <= emaFast1)
      return false;
   if(RequireStrongTrend && atrTrend > 0 && gap < atrTrend * MinEMAGapATR)
      return false;
   if(RequireEMASlope && atrTrend > 0 && slope < atrTrend * MinSlopeATR)
      return false;
   return true;
}

bool BearTrend()
{
   double emaFast1 = iMA(Symbol(), TrendTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
   double emaFast2 = iMA(Symbol(), TrendTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 2);
   double emaSlow1 = iMA(Symbol(), TrendTF, SlowEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
   double close1 = iClose(Symbol(), TrendTF, 1);
   double atrTrend = GetATR(TrendTF, 1);
   double gap = emaSlow1 - emaFast1;
   double slope = emaFast2 - emaFast1;

   if(emaFast1 >= emaSlow1 || close1 >= emaFast1)
      return false;
   if(RequireStrongTrend && atrTrend > 0 && gap < atrTrend * MinEMAGapATR)
      return false;
   if(RequireEMASlope && atrTrend > 0 && slope < atrTrend * MinSlopeATR)
      return false;
   return true;
}

bool BullPullbackSignal()
{
   double emaFast = iMA(Symbol(), EntryTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
   double atr = GetATR(EntryTF, 1);
   double low1 = iLow(Symbol(), EntryTF, 1);
   double high1 = iHigh(Symbol(), EntryTF, 1);
   double close1 = iClose(Symbol(), EntryTF, 1);
   double open1 = iOpen(Symbol(), EntryTF, 1);
   double high2 = iHigh(Symbol(), EntryTF, SignalLookbackBars);
   double body = CandleBody(EntryTF, 1);
   double upperWick = high1 - MathMax(open1, close1);
   double distanceFromEMA = MathAbs(close1 - emaFast);
   bool pullbackNearEMA = (MathAbs(low1 - emaFast) <= atr * PullbackToleranceATR) || (low1 <= emaFast);
   bool bullishClose = close1 > open1;
   bool closeAboveEMA = close1 > emaFast;
   bool bodyStrongEnough = (atr > 0 && body >= atr * MinBodyATR);
   bool breakout = close1 > (high2 + atr * MinBreakoutATR);
   bool notOverextended = (atr <= 0 || distanceFromEMA <= atr * MaxEntryDistanceFromEMAATR);
   bool wickAcceptable = (body <= 0 || upperWick <= body * MaxWickToBodyRatio);

   if(UseCandleConfirmation)
      return (pullbackNearEMA && bullishClose && bodyStrongEnough && breakout && wickAcceptable && notOverextended && (!RequirePriceOnEntrySide || closeAboveEMA));
   return (pullbackNearEMA && breakout && wickAcceptable && notOverextended && (!RequirePriceOnEntrySide || closeAboveEMA));
}

bool BearPullbackSignal()
{
   double emaFast = iMA(Symbol(), EntryTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
   double atr = GetATR(EntryTF, 1);
   double high1 = iHigh(Symbol(), EntryTF, 1);
   double low1 = iLow(Symbol(), EntryTF, 1);
   double close1 = iClose(Symbol(), EntryTF, 1);
   double open1 = iOpen(Symbol(), EntryTF, 1);
   double low2 = iLow(Symbol(), EntryTF, SignalLookbackBars);
   double body = CandleBody(EntryTF, 1);
   double lowerWick = MathMin(open1, close1) - low1;
   double distanceFromEMA = MathAbs(close1 - emaFast);
   bool pullbackNearEMA = (MathAbs(high1 - emaFast) <= atr * PullbackToleranceATR) || (high1 >= emaFast);
   bool bearishClose = close1 < open1;
   bool closeBelowEMA = close1 < emaFast;
   bool bodyStrongEnough = (atr > 0 && body >= atr * MinBodyATR);
   bool breakdown = close1 < (low2 - atr * MinBreakoutATR);
   bool notOverextended = (atr <= 0 || distanceFromEMA <= atr * MaxEntryDistanceFromEMAATR);
   bool wickAcceptable = (body <= 0 || lowerWick <= body * MaxWickToBodyRatio);

   if(UseCandleConfirmation)
      return (pullbackNearEMA && bearishClose && bodyStrongEnough && breakdown && wickAcceptable && notOverextended && (!RequirePriceOnEntrySide || closeBelowEMA));
   return (pullbackNearEMA && breakdown && wickAcceptable && notOverextended && (!RequirePriceOnEntrySide || closeBelowEMA));
}

bool PlaceOrder(int orderType, double lots, double price, double sl, double tp, string comment, color arrowColor)
{
   RefreshRates();
   int ticket = OrderSend(Symbol(), orderType, lots, price, Slippage, sl, tp, comment, MagicNumber, 0, arrowColor);
   if(ticket < 0)
   {
      int err = GetLastError();
      DebugLog("OrderSend failed. type=" + IntegerToString(orderType) + ", lots=" + DoubleToStr(lots, 2) + ", err=" + IntegerToString(err));
      ResetLastError();
      return false;
   }

   DebugLog("Order opened successfully. ticket=" + IntegerToString(ticket) + ", type=" + IntegerToString(orderType) + ", lots=" + DoubleToStr(lots, 2));
   return true;
}

void OpenBuy()
{
   RefreshRates();
   double atr = GetATR(EntryTF, 1);
   double swingLow = iLow(Symbol(), EntryTF, 1);
   double minStopDistance = GetBrokerMinStopDistance();
   double stopDist = MathMax(atr * StopATRMult, Ask - swingLow + atr * 0.15);
   if(minStopDistance > 0)
      stopDist = MathMax(stopDist, minStopDistance);
   double sl = NormalizeDouble(Ask - stopDist, Digits);
   sl = EnforceEntrySLDistance(OP_BUY, Ask, sl, minStopDistance);
   double tp = NormalizeDouble(Ask + stopDist * TakeProfitRR, Digits);
   double lots = CalcLots(stopDist);
   if(lots <= 0)
   {
      DebugLog("OpenBuy aborted because calculated lot size is <= 0.");
      return;
   }
   PlaceOrder(OP_BUY, lots, Ask, sl, tp, "Robi XAU Trend Buy", clrBlue);
}

void OpenSell()
{
   RefreshRates();
   double atr = GetATR(EntryTF, 1);
   double swingHigh = iHigh(Symbol(), EntryTF, 1);
   double minStopDistance = GetBrokerMinStopDistance();
   double stopDist = MathMax(atr * StopATRMult, swingHigh - Bid + atr * 0.15);
   if(minStopDistance > 0)
      stopDist = MathMax(stopDist, minStopDistance);
   double sl = NormalizeDouble(Bid + stopDist, Digits);
   sl = EnforceEntrySLDistance(OP_SELL, Bid, sl, minStopDistance);
   double tp = NormalizeDouble(Bid - stopDist * TakeProfitRR, Digits);
   double lots = CalcLots(stopDist);
   if(lots <= 0)
   {
      DebugLog("OpenSell aborted because calculated lot size is <= 0.");
      return;
   }
   PlaceOrder(OP_SELL, lots, Bid, sl, tp, "Robi XAU Trend Sell", clrRed);
}

bool ModifyOrderSL(int ticket, double openPrice, double newSL, double takeProfit, color arrowColor)
{
   bool ok = OrderModify(ticket, openPrice, newSL, takeProfit, 0, arrowColor);
   if(!ok)
   {
      int err = GetLastError();
      DebugLog("OrderModify failed. ticket=" + IntegerToString(ticket) + ", err=" + IntegerToString(err));
      ResetLastError();
      return false;
   }
   return true;
}

bool ModifyOrderTP(int ticket, double openPrice, double stopLoss, double newTP, color arrowColor)
{
   bool ok = OrderModify(ticket, openPrice, stopLoss, newTP, 0, arrowColor);
   if(!ok)
   {
      int err = GetLastError();
      DebugLog("OrderModify (TP) failed. ticket=" + IntegerToString(ticket) + ", err=" + IntegerToString(err));
      ResetLastError();
      return false;
   }
   return true;
}

bool TryExtendWinnerTakeProfit(bool isBuy, double openPrice, double risk, double rrNow)
{
   if(!EnableWinnerTakeProfitExtension || rrNow < WinnerExtensionTriggerRR)
      return false;

   double currentTP = OrderTakeProfit();
   double desiredTP = isBuy ? openPrice + risk * WinnerExtendedTakeProfitRR : openPrice - risk * WinnerExtendedTakeProfitRR;
   desiredTP = NormalizeDouble(desiredTP, Digits);

   if(isBuy)
   {
      if(desiredTP <= currentTP + Point)
         return false;
   }
   else
   {
      if(desiredTP >= currentTP - Point)
         return false;
   }

   color arrowColor = isBuy ? clrMagenta : clrOrange;
   if(ModifyOrderTP(OrderTicket(), openPrice, OrderStopLoss(), desiredTP, arrowColor))
   {
      DebugLog("Winner TP extended. ticket=" + IntegerToString(OrderTicket()) + ", rr=" + DoubleToStr(rrNow, 2) + ", targetRR=" + DoubleToStr(WinnerExtendedTakeProfitRR, 2));
      return true;
   }
   return false;
}

bool ExitOrderNow(int ticket, double lots, double closePrice, color arrowColor)
{
   bool ok = OrderClose(ticket, lots, closePrice, Slippage, arrowColor);
   if(!ok)
   {
      int err = GetLastError();
      DebugLog("OrderClose failed. ticket=" + IntegerToString(ticket) + ", err=" + IntegerToString(err));
      ResetLastError();
      return false;
   }
   DebugLog("Order closed by exit logic. ticket=" + IntegerToString(ticket));
   return true;
}

bool BuyEMAFailureExit(double rrNow, double emaFast, double close1, double open1, int barsSinceEntry, double emaDelta)
{
   if(!UseExitOnEMAFailure
      || rrNow < MinRRForEMAFailure
      || barsSinceEntry < MinBarsForExit
      || emaDelta < MinEMADelta)
      return false;

   return (close1 < emaFast && close1 < open1);
}

bool SellEMAFailureExit(double rrNow, double emaFast, double close1, double open1, int barsSinceEntry, double emaDelta)
{
   if(!UseExitOnEMAFailure
      || rrNow < MinRRForEMAFailureBear
      || barsSinceEntry < MinBarsForExitBear
      || emaDelta < MinEMADeltaBear)
      return false;

   return (close1 > emaFast && close1 > open1);
}

double BuyLockedSLFromRR(double openPrice, double risk, double rrNow, double currentSL)
{
   double newSL = currentSL;

   if(rrNow >= BreakEvenRR)
      newSL = MathMax(newSL, openPrice + risk * BreakEvenLockRR);
   if(rrNow >= RRStage2)
      newSL = MathMax(newSL, openPrice + risk * RRStage2LockRR);
   if(rrNow >= RRStage3)
      newSL = MathMax(newSL, openPrice + risk * RRStage3LockRR);

   return NormalizeDouble(newSL, Digits);
}

double SellLockedSLFromRR(double openPrice, double risk, double rrNow, double currentSL)
{
   double newSL = currentSL;

   if(currentSL == 0)
      newSL = openPrice + risk * 1000;

   if(rrNow >= BreakEvenRR)
      newSL = MathMin(newSL, openPrice - risk * BreakEvenLockRR);
   if(rrNow >= RRStage2)
      newSL = MathMin(newSL, openPrice - risk * RRStage2LockRR);
   if(rrNow >= RRStage3)
      newSL = MathMin(newSL, openPrice - risk * RRStage3LockRR);

   return NormalizeDouble(newSL, Digits);
}

void ManageTrades()
{
   double atr = GetATR(EntryTF, 1);
   double minStopDistance = GetBrokerMinStopDistance();

   for(int i=OrdersTotal()-1; i>=0; i--)
   {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderSymbol() != Symbol() || OrderMagicNumber() != MagicNumber) continue;

      if(OrderType() == OP_BUY)
      {
         double risk = OrderOpenPrice() - OrderStopLoss();
         if(risk <= 0) continue;
         double rrNow = (Bid - OrderOpenPrice()) / risk;

         if(UseExitOnEMAFailure)
         {
            double emaFast = iMA(Symbol(), EntryTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
            double close1 = iClose(Symbol(), EntryTF, 1);
            double open1 = iOpen(Symbol(), EntryTF, 1);
            double emaDelta = NormalizeDouble(emaFast - close1, Digits + 2);
            int barsSinceEntry = BarsSinceEntry(OrderOpenTime());
            if(BuyEMAFailureExit(rrNow, emaFast, close1, open1, barsSinceEntry, emaDelta))
            {
               DebugLog("EMA failure exit triggered for buy. ticket=" + IntegerToString(OrderTicket()) + ", rr=" + DoubleToStr(rrNow, 2)
                        + ", barsSinceEntry=" + IntegerToString(barsSinceEntry)
                        + ", emaDelta=" + DoubleToStr(emaDelta, Digits + 2));
               if(ExitOrderNow(OrderTicket(), OrderLots(), Bid, clrBlue))
                  continue;
            }
         }

         TryExtendWinnerTakeProfit(true, OrderOpenPrice(), risk, rrNow);

         double newSL = BuyLockedSLFromRR(OrderOpenPrice(), risk, rrNow, OrderStopLoss());

         double trailSL = NormalizeDouble(Bid - atr * TrailATRMult, Digits);
         if(rrNow >= TrailStartRR && trailSL > newSL)
            newSL = trailSL;

         RefreshRates();
         if(Bid - newSL < minStopDistance)
            newSL = NormalizeDouble(Bid - minStopDistance, Digits);

         if(newSL > OrderStopLoss() && newSL < Bid)
            ModifyOrderSL(OrderTicket(), OrderOpenPrice(), newSL, OrderTakeProfit(), clrBlue);
      }
      else if(OrderType() == OP_SELL)
      {
         double risk = OrderStopLoss() - OrderOpenPrice();
         if(risk <= 0) continue;
         double rrNow = (OrderOpenPrice() - Ask) / risk;

         if(UseExitOnEMAFailure)
         {
            double emaFast = iMA(Symbol(), EntryTF, FastEMA, 0, MODE_EMA, PRICE_CLOSE, 1);
            double close1 = iClose(Symbol(), EntryTF, 1);
            double open1 = iOpen(Symbol(), EntryTF, 1);
            double emaDelta = NormalizeDouble(close1 - emaFast, Digits + 2);
            int barsSinceEntry = BarsSinceEntry(OrderOpenTime());
            if(SellEMAFailureExit(rrNow, emaFast, close1, open1, barsSinceEntry, emaDelta))
            {
               DebugLog("EMA failure exit triggered for sell. ticket=" + IntegerToString(OrderTicket()) + ", rr=" + DoubleToStr(rrNow, 2)
                        + ", barsSinceEntry=" + IntegerToString(barsSinceEntry)
                        + ", emaDelta=" + DoubleToStr(emaDelta, Digits + 2));
               if(ExitOrderNow(OrderTicket(), OrderLots(), Ask, clrRed))
                  continue;
            }
         }

         TryExtendWinnerTakeProfit(false, OrderOpenPrice(), risk, rrNow);

         double newSL = SellLockedSLFromRR(OrderOpenPrice(), risk, rrNow, OrderStopLoss());

         double trailSL = NormalizeDouble(Ask + atr * TrailATRMult, Digits);
         if(rrNow >= TrailStartRR && trailSL < newSL)
            newSL = trailSL;

         RefreshRates();
         if(newSL - Ask < minStopDistance)
            newSL = NormalizeDouble(Ask + minStopDistance, Digits);

         if((OrderStopLoss() == 0 || newSL < OrderStopLoss()) && newSL > Ask)
            ModifyOrderSL(OrderTicket(), OrderOpenPrice(), newSL, OrderTakeProfit(), clrRed);
      }
   }
}

void OnTick()
{
   RefreshRates();
   UpdateLastClosedTradeTime();
   ManageTrades();

   if(!IsNewBar()) return;

   double currentADX = 0;
   if(UseADXFilter)
      currentADX = iADX(Symbol(), TrendTF, ADXPeriod, PRICE_CLOSE, MODE_MAIN, 1);

   CaptureVolatilityRatio();
   string sessionLabel = CurrentSessionLabel();
   if(!InSession())
   {
      DebugLog("No entry: outside configured trading session. sessionState=" + sessionLabel + ", hourUTC=" + IntegerToString(TimeHour(TimeGMT())));
      return;
   }
   if(!SpreadOK()) return;
   if(HasCooldown()) return;
   if(OneTradeAtATime && CountOpenPositions() > 0)
   {
      DebugLog("No entry: existing open position detected.");
      return;
   }

   bool bullTrend = BullTrend();
   bool bearTrend = BearTrend();
   bool bullSignal = BullPullbackSignal();
   bool bearSignal = BearPullbackSignal();

   if(!startupContextLogged)
   {
      startupContextLogged = true;
      DebugLog("First new-bar evaluation reached. " + BuildFingerprint());
   }

   DebugLog("Bar check => bullTrend=" + IntegerToString(bullTrend) + ", bearTrend=" + IntegerToString(bearTrend) + ", bullSignal=" + IntegerToString(bullSignal) + ", bearSignal=" + IntegerToString(bearSignal));

   if(bullTrend && bullSignal && ADXTrendStrengthOK(false, currentADX) && VolatilityRegimeOKForDirection(false))
   {
      OpenBuy();
      return;
   }

   if(bearTrend && bearSignal)
   {
      bool bearAdxOk = ADXTrendStrengthOK(true, currentADX);
      bool bearVolOk = VolatilityRegimeOKForDirection(true);
      if(bearAdxOk && bearVolOk)
      {
         OpenSell();
         return;
      }

      DebugLog("Bear entry blocked after trend/signal: currentADX=" + DoubleToStr(currentADX, 2)
               + ", minADXBear=" + DoubleToStr(MinADXTrendStrengthBear, 2)
               + ", adxOk=" + IntegerToString(bearAdxOk ? 1 : 0)
               + ", lastATRRatio=" + DoubleToStr(lastATRRatio, 2)
               + ", ratioValid=" + IntegerToString(lastATRRatioValid ? 1 : 0)
               + ", minATRBear=" + DoubleToStr(MinATRRatioToBaselineBear, 2)
               + ", bearATRRelaxation=" + DoubleToStr(BearATRRelaxation, 2)
               + ", volOk=" + IntegerToString(bearVolOk ? 1 : 0));
   }
}
