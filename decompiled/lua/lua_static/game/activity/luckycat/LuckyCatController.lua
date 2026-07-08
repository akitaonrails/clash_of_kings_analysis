local LuckyCatController = class("LuckyCatController")
local LuckyCatControllerInstance = nil

function LuckyCatController:getInstance()
  if LuckyCatControllerInstance == nil then
    LuckyCatControllerInstance = LuckyCatController.new()
  end
  return LuckyCatControllerInstance
end

function LuckyCatController:ctor()
  self.cmd = require("game.activity.luckycat.LuckyCatCmd").new()

  --self.raffleCoins 抽奖币
  --self.ballNum 抽到的小球的数量
  self.m_activityId = "57692"
end

---------------------------- Net ----------------------------

function LuckyCatController:getData(callback)
  self.cmd:reqGetData(function(data)
    --此处需要将一些数据缓存起来，做判断
    self:refreshData(data)
    local d = {}
    d.ballNum = self.ballNum
    d.raffleCoins = self.raffleCoins
    d.costs = self.costs
    callback(d)
  end)
end

function LuckyCatController:getCoinNum()
  if self.costItemId == nil then return 0 end
  local tinfo = ToolController:call("getToolInfoForLua", atoi(self.costItemId))
  if tinfo then
    self.raffleCoins = tonumber(tinfo:call("getCNT"))
    return self.raffleCoins
  end
  return 0
end

function LuckyCatController:refreshData(data)
  dump(data)
  --活动结束时间
  self.activityEndTime = tonumber(data.activityEndTime)/1000 - getTimeStamp()
  --购买礼包信息
  self.exchangeIds = string.split(data.exchangeIds, ",")

  --消耗币信息
  self.costItemId = data.costItem
  local tinfo = ToolController:call("getToolInfoForLua", atoi(data.costItem))
  dump(tinfo)
  if tinfo then
    dump(tinfo:call("getCNT"))
    self.raffleCoins = tonumber(tinfo:call("getCNT"))
  else
    self.raffleCoins = 0
  end
  --球信息
  local ballInfo = ToolController:call("getToolInfoForLua", atoi(data.rewardItem))
  dump(ballInfo)
  if ballInfo then
    dump(ballInfo:call("getCNT"))
    self.ballNum = tonumber(ballInfo:call("getCNT"))
  else
    self.ballNum = 0
  end
  --抽奖消耗
  --[[
        self.costs[1] 1次抽奖的消耗值
        self.costs[10] 十连抽的消耗值
    ]]
  self.costs = {}
  local cos = string.split(data.drawCost, "|")
  for _, v in pairs(cos) do
    local cc = string.split(v, ";")
    self.costs[tonumber(cc[1])] = tonumber(cc[2])
  end
end

--抽奖
function LuckyCatController:raffle(isTen)
  local coins = self.costs[1]
  if isTen then
    coins = self.costs[10]
  end
  if self.raffleCoins < coins then --抽奖币不足
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.costItemId) --.exchangeIds[1]) --itemID
    PopupViewController:call("addPopupView", view)
    self.canRaffle = true
    return false
  end
  self.cmd:reqRaffle(isTen, function(data) --礼包抽完了，拿到了抽奖结果
    --缓存抽奖数据，发送消息让面板自己来取结果
    self.raffleData = data
    self.raffleData.isTen = isTen
    CCSafeNotificationCenter:postNotification("LuckyCatController_getraffle")
  end)
end

function LuckyCatController:isOpen()
  local open = true
  dump(isFunOpenByKey("lucky_cat"))
  dump(ActivityController.getInstance():isActivityOpenWithTime(self.m_activityId))
  open = open and isFunOpenByKey("lucky_cat")
  open = open and ActivityController.getInstance():isActivityOpenWithTime(self.m_activityId)
  return open
end

function LuckyCatController:openGift()
  local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
  local view = ItemGetMethodView:create(self.costItemId) --.exchangeIds[1]) --itemID
  PopupViewController:call("addPopupView", view)
end

---------------------------- UI ----------------------------

function LuckyCatController:showView()
  if not self:isOpen() then
    return
  end
  if isCrossServerNow() then
    LuaController:flyHint("", "", getLang("610002")) --610002=跨服时，不可使用本功能
    return
  end
  CCLoadSprite:call("loadDynamicResourceByName", "LuckyCat_face")
  local view = Drequire("game.activity.luckycat.LuckyCatMainView"):create()
  PopupViewController:addPopupInView(view)
  LogController:postEventLog("BI_OPEN_LUCKYCAT_VIEW")
end

--打开兑换商店 通用商城 mallId 137
function LuckyCatController:openShop()
  -- local view = Drequire("game.activity.Monopoly.MonopolyShop"):create(137)
  local view = Drequire("game.activity.luckycat.LuckyCatShop"):create(137)
  PopupViewController:addPopupView(view)
end

function LuckyCatController:openResultView(data)
  local view = Drequire("game.activity.luckycat.LuckyCatResultView"):create(data, self.costs)
  PopupViewController:addPopupView(view)
end

return LuckyCatController
