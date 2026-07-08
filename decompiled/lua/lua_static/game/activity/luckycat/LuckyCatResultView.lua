--欢乐招财猫

local LuckyCatResultView = class("LuckyCatResultView", function()
  return PopupBaseView:call("create")
end)

function LuckyCatResultView:create(data, costs)
  local view = LuckyCatResultView:new()
  Drequire("game.activity.luckycat.LuckyCatResultView_ui"):create(view, 0)
  if view:initView(data, costs) == false then
    return nil
  end
  return view
end

function LuckyCatResultView:initView(data, costs)
  self.ctl = require("game.activity.luckycat.LuckyCatController").getInstance()
  self.isTen = data.isTen
  --更新视图

  if data.special == "1" then
    self.ui.m_dajiangBg1:setVisible( true )
    self.ui.m_dajiangBg:setVisible( true )
    self.ui.m_putongBg:setVisible( false )
  else 
    self.ui.m_dajiangBg1:setVisible( false )
    self.ui.m_dajiangBg:setVisible( false )
    self.ui.m_putongBg:setVisible( true )
  end

  CCCommonUtilsForLua:setButtonTitle(self.ui.m_shopBtn, "\n\n\n\n\n"..getLang("351402") ) --351402=兑换商店
  self.ui.m_num:setString("x"..data.addNum)
  CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang("52511225")) --52511225=选购道具
  local lid = getLang("9461862", 1) --costs[1]) --$$再抽一次"
  if self.isTen then
    lid = getLang("9461862", 10) --costs[2]) --$$再抽十次"
  end
  CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAgain, lid)
  self.ui.m_numTxt:setString(getLang("107502")) --107502=恭喜！

  local function touchHandle(eventType, x, y)
    if eventType == "began" then
      return self:onTouchBegan(x, y)
    elseif eventType == "ended" then
      self:onTouchEnded(x, y)
    end
  end

  self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
  self.ui.m_touchLayer:setTouchEnabled(true)
  self.ui.m_touchLayer:setSwallowsTouches(false)
  self.ctl.canRaffle = true
  return true
end

function LuckyCatResultView:onEnter()
  if self.entry then
    unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
  end
  self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function LuckyCatResultView:updateTime()
  --182078=剩余时间:{0}
  if self.ctl.activityEndTime >= 0 then
    self.ui.m_time:setString(getLang("182078", CC_SECTOA(self.ctl.activityEndTime)))
    self.ctl.activityEndTime = self.ctl.activityEndTime - 1
  else
    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
  end
end

function LuckyCatResultView:onExit()
  if self.entry then
    unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
  end
end

--再来一次
function LuckyCatResultView:onAgainClick()
  self:call("closeSelf")
  if self.ctl.canRaffle == true then 
    self.ctl.canRaffle = false
    self.ctl:raffle(self.isTen)
  end
end

--选购道具
function LuckyCatResultView:onBuyClick()
  self:call("closeSelf")
  self.ctl:openShop()
end

function LuckyCatResultView:onCloseClick()
  self:call("closeSelf")
end

function LuckyCatResultView:onTouchBegan(x, y)
  if isTouchInside(self.ui.m_touchLayer, x, y) then
    self.touchPoint = ccp(x, y)
    return true
  end
  return false
end

function LuckyCatResultView:onTouchEnded(x, y)
  if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
    return
  end
  self:call("closeSelf")
end

return LuckyCatResultView

