-- pve坐标跳转界面
local PVEMoveToView = class("PVEMoveToView",
    function()
        return PopupBaseView:create()
    end
)
PVEMoveToView.__index = PVEMoveToView

local pveMapSize = 500

function PVEMoveToView:create(from)
	local view = PVEMoveToView.new()
	if view:initView(from) == false then
		return nil
	end
  	return view
end

function PVEMoveToView:initView(from)
    if self:init(true, 0) == false then
        return false    
    end

	self:setHDPanelFlag(true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PVEMoveToView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return false
    end
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    self:addChild(nodeccb)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    registerNodeEventHandler(self)
    self:registerTouchFuncs()
    if self.m_bIsPad then
        nodeccb:setScale(2.4)
        nodeccb:setPosition(cc.p((realSize.width - 640)*0.5, (realSize.height - 852)*0.5))
    else
        nodeccb:setPositionY((realSize.height - 852)*0.5)
    end
    self.m_from = from
    self:initViewData()
    return true
end

function PVEMoveToView:onEnter()
    
end

function PVEMoveToView:onExit()
    
end

function PVEMoveToView:onTouchBegan(x, y)
    if self.m_editOpen then
        self.m_editOpen = false
        return
    end
    self.touchType = nil
    if not isTouchInside(self.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function PVEMoveToView:onTouchMoved(x, y)

end

function PVEMoveToView:onTouchEnded(x, y)
    if self.touchType == 1 and not isTouchInside(self.m_touchNode, x, y) then
        self:closeSelf()
    end
end

function PVEMoveToView:initViewData()

    self.m_lbTitle:setString(getLang("108528"))   	-- //输入坐标
    self.m_xLabel:setString(getLang("108529"))	-- X:
    self.m_yLabel:setString(getLang("108530"))	-- Y:
    CCCommonUtilsForLua:setButtonTitle(self.m_GotoBtn, getLang("119069"))

    local world = WorldController:call("getInstance")
    local lastInputX = world:getProperty("lastInputX")
    local lastInputY = world:getProperty("lastInputY")
    -- local lastInputZ = world:getProperty("lastInputZ")
    local uiComponent = UIComponent:call("getInstance")

    -- x:
    self.m_xEdit = self:createEditBox(self.m_xNode, "01_24.png", 4)
    if lastInputX ~= -1 then
        self.m_xEdit:setText(tostring(lastInputX))
    else
        self.m_xEdit:setText(tostring(uiComponent:getProperty("m_xCoordText"):call("getString")))
    end

    -- y:
    self.m_yEdit = self:createEditBox(self.m_yNode, "01_24.png", 4)
    if lastInputY ~= -1 then
        self.m_yEdit:setText(tostring(lastInputY))
    else
        self.m_yEdit:setText(tostring(uiComponent:getProperty("m_yCoordText"):call("getString")))
    end
end

function PVEMoveToView:createEditBox(baseNode, pic, maxLength)
    local editSize = baseNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", pic)
    local editBox = CCEditBox:create(editSize,editpic)
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    editBox:setFontColor(cc.c3b(96, 93, 91))
    editBox:setPlaceholderFontColor(cc.c3b(96, 93, 91))
    editBox:setText("0")
    editBox:setMaxLength(maxLength)
    editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    baseNode:addChild(editBox)

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
        elseif tostring(pSender) == "return" then
            self:editBoxReturn(editBox)
        elseif tostring(pSender) == "changed" then
        end
    end
    editBox:registerScriptEditBoxHandler(editCB) 

    return editBox
end

function PVEMoveToView:editBoxReturn(editBox)
    local reEdit = false
    local value = tonumber(editBox:getText())
    self.m_editOpen = false
    if value == nil then
        return 
    end
    if editBox == self.m_xEdit then
        if value >= pveMapSize then
            value = pveMapSize - 1
            reEdit = true
        elseif value < 0 then
            value = 0
            reEdit = true
        end
    elseif editBox == self.m_yEdit then
        if value >= pveMapSize then
            value = pveMapSize - 1
            reEdit = true
        elseif value < 0 then
            value = 0
            reEdit = true
        end
    end

    if reEdit then
        editBox:setText(tostring(value))
    end
end

function PVEMoveToView:keyPressedBtnGoto()
    local x = tonumber(self.m_xEdit:getText())
    local y = tonumber(self.m_yEdit:getText())

    if x >= pveMapSize then
        x = pveMapSize - 1
    elseif x < 0 then
        x = 0
    end

    if y >= pveMapSize then
        y = pveMapSize - 1
    elseif y < 0 then
        y = 0
    end

    WorldController:call("getInstance"):setProperty("lastInputX", x)
    WorldController:call("getInstance"):setProperty("lastInputY", y)
    PVEMapController:call("getInstance"):call("gotoTilePoint", cc.p(x, y), false)

    -- PopupViewController:call("removePopupView", self)
    self:closeSelf()
end

function PVEMoveToView:onFavoriteBtnClick()
    if self.m_editOpen then
        self.m_editOpen = false
        return
    end

    PopupViewController:call("removePopupView", self)
    local view = Drequire("game.WorldMapView.FavoriteListView").create()
    PopupViewController:addPopupInView(view)
end
return PVEMoveToView

