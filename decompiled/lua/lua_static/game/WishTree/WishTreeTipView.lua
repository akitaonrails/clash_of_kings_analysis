
--许愿树活动 提示界面

local WishTreeTipView = class("WishTreeTipView", function()
        return PopupBaseView:create()
    end)

function WishTreeTipView:ctor()
    self.ctrl = require("game.WishTree.WishTreeController").getInstance()
end

function WishTreeTipView:create()
    local view = WishTreeTipView.new()
    Drequire("game.WishTree.WishTreeTipView_ui"):create(view, 0)
    if view:initView(data) then return view end
end
function WishTreeTipView:initView()
    self:registerTouch()
    self.returnNum = math.floor(self.ctrl.rate/100 * self.ctrl.yesterdayUse +0.5)-- 四舍五入
    self.ui.m_lbText1:setString(getLang("380206")..self.ctrl.yesterdayUse)
    self.ui.m_lbText2:setString(getLang("380207")..self.ctrl.rate.."%")
    self.ui.m_lbText3:setString(getLang("380208")..self.returnNum)
    if self.ctrl.yesterdayItemId ~= "" then
      local itemData = {quiz =1 ,itemId = self.ctrl.yesterdayItemId,type = 0,num =   self.returnNum}
      local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
      item:refreshCell( itemData)
      item:setAnchorPoint(ccp(0.5, 0.5))
      item:setScale(1.1)
      self.ui.m_nodeItem:addChild(item)
      self.ui.m_nodeItem:setPosition(cc.p( self.ui.m_lbText4:getPositionX() + self.ui.m_lbText4:getContentSize().width +60,self.ui.m_lbText4:getPositionY()))
    end
    self.ui.m_btnGet:setEnabled(not self.ctrl.isYesterDayReturn and   self.returnNum > 0 )
    return true
end
function WishTreeTipView:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
          self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(true)
  
  end
function WishTreeTipView:onTouchBegan( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
      return true
    end
    return false
  end
  
  
  function WishTreeTipView:onTouchEnded( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
        PopupViewController:call("removePopupView", self)
    end
  end
  
  function WishTreeTipView:onCloseButtonClick( ... )
      PopupViewController:call("removePopupView", self)
  end 

  function WishTreeTipView:onClickReturnReward(  )
      self.ui.m_btnGet:setEnabled(false)
      self.ctrl:reqReturnReward( self.returnNum)
      PopupViewController:call("removePopupView", self)
  end

  function WishTreeTipView:onExit()
      
  end

  function WishTreeTipView:onEnter()
      
  end





return WishTreeTipView
