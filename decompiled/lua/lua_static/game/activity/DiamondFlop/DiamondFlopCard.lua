--钻石翻牌活动  翻牌鉴宝卡牌

local DiamondFlopCard = class("DiamondFlopCard", cc.Layer)
function DiamondFlopCard:initCell(info)
    self.ui.m_nodeItem:setVisible(false)
    self.ctrl = require("game.activity.DiamondFlop.DiamondFlopCtr"):getInstance()
    local key = info.item.itemId.."x" ..info.item.num
    info.item.showParticle = self.ctrl.rateRewardPool[key]
    self.item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    self.item:refreshCell( info.item)
    self.item:setAnchorPoint(ccp(0.5, 0.5))
    self.item:setScale(1.2)
    
    self.ui.m_nodeItem:addChild(self.item)
    
end
function DiamondFlopCard:create(info)
    local view = DiamondFlopCard.new()
  
    Drequire("game.activity.DiamondFlop.DiamondFlopCard_ui"):create(view, 0)
    view:initCell(info)
    return view
end


function DiamondFlopCard:refreshCell( info, idx )
    self.info = info
   -- status 牌子的状态 0没有翻开过  1上次翻开的  2翻开过但是没中的  3翻开并且领奖了的
   --self.ui.m_sprCardBG:setVisible( info.status == 0  or  info.status == 2)
   self.ui.m_rwdNode:setVisible(info.status == 3  or info.status == 1 )
   self.ui.m_nodeItem:setVisible(false)
   if info.status == 3  or info.status == 1 then
      self.ui.m_nodeItem:setVisible(true)
   
      self.ui.m_lbNum:setString(info.item.num)
   end
  
   self.ui.m_lbFree:setVisible(info.status == 2 )
 
   self.ui.m_nodeBuy:setVisible(info.status == 0 )
   self.ui.m_lbCost:setVisible( self.ctrl.leftfreeFlop <=0 )
   self.ui.m_lbCost:setString(self.ctrl.nextDiamond)
   self.ui.m_nodeFree:setVisible(self.ctrl.leftfreeFlop > 0)
 
   
end
function DiamondFlopCard:isCanTouch(  )
    return self.info.status == 0 or self.info.status == 2
end

function DiamondFlopCard:setSelect(isVisible)
    self.ui.m_sprSelect:setVisible(isVisible)
end
function DiamondFlopCard:runFlipAction(callBack)
  local action1 = cc.ScaleTo:create(0.16,0.1,1)
  local action2 = cc.ScaleTo:create(0.055,0.15,1)
  local action3 = cc.ScaleTo:create(0.01,1,1)
  if callBack then
    local callFunc = cc.CallFunc:create(callBack)
    local sequence = cc.Sequence:create(action1,action2,callFunc,action3)
     self:runAction(sequence)
  else
    local sequence = cc.Sequence:create(action1,action2,action3)
    self:runAction(sequence)
  end
end
function DiamondFlopCard:onEnter()
    --registerScriptObserver(self, self.getRewardBack, "DiamondFlopCard_touch")
end

function DiamondFlopCard:onExit()
    --unregisterScriptObserver(self, "DiamondFlopCard_touch")
end



return DiamondFlopCard
