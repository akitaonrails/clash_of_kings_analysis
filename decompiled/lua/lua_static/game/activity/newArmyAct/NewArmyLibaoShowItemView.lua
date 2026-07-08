--新兵起航 礼包购买界面
local SuperClass = Drequire("game.callFriends_v2.inviteLibao.InviteLibaoShowItemView")
local NewArmyLibaoShowItemView = class("NewArmyLibaoShowItemView", SuperClass)

function NewArmyLibaoShowItemView:initView(param,isCanBuy)
     self.super.initView(self,param)
     local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("newArmy_6.png")
     if frame then
        self.ui.m_sprGoldTitle:setSpriteFrame(frame)
        self.ui.m_sprGoldTitle:setPosition(ccp(-290,230))
        self.ui.m_sprGoldTitle:setFlipX(false)
     end
     self.ui.m_ListTitle:setVisible(false)
     self.ui.m_getGoldNumText:setVisible(false)
     self.isCanBuy = isCanBuy
     return true
end

function NewArmyLibaoShowItemView:create(data,isCanBuy)
    local view = NewArmyLibaoShowItemView.new()
     CCLoadSprite:call("loadDynamicResourceByName", "newArmy_face")
  
     Drequire("game.callFriends_v2.inviteLibao.InviteLibaoShowItemView_ui"):create(view, 0)
    if view:initView(data,isCanBuy) then return view end
end

function NewArmyLibaoShowItemView:onClickCommonCostBtn( )
   if self.isCanBuy ~=nil and self.isCanBuy == false then
      local text = getLang("50030116")
       YesNoDialog:show(text)
       return
   end
	self.super.onClickCommonCostBtn(self)
end

return NewArmyLibaoShowItemView