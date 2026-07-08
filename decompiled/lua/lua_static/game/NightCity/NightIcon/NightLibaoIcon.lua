--[[
    NightLibaoIcon
    永夜城-主界面礼包
]]
local NightLibaoIcon = class('NightLibaoIcon', Drequire("game.UIComponent.CommonTouchScaleNode"))

function NightLibaoIcon.create( iconSize, contentSize )
    local node = NightLibaoIcon.new(iconSize)
    if node:initView(iconSize, contentSize) then
        return node
    end
end

function NightLibaoIcon:initView( iconSize, contentSize )
    iconSize = cc.size(100, 100)
    self.m_iconSize = iconSize
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
      self:registerScriptHandler(onNodeEvent)    

    self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)

    local list = LiBaoController.getInstance():getCurLiBaoMapInLua(330)
    if #list > 0 then
        local iconSpr = Drequire("game.LiBao.LibaoExchangeCommonIcon").createByGiftList(list)
        if iconSpr then
            self:addChild(iconSpr)
            iconSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
        end
    else
        return false
    end

    return true
end

function NightLibaoIcon:touchEvent( ... )
    --点击
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("BlackFeather_2")
    PopupViewController:addPopupView(view)
end

function NightLibaoIcon:onSceneChanged(sceneId)
    --切换场景
    
end

function NightLibaoIcon:onEnter()

end

function NightLibaoIcon:onExit()

end

return NightLibaoIcon