local MoveToView = class("MoveToView",
    function()
        return PopupBaseView:create()
    end
)
MoveToView.__index = MoveToView

function MoveToView:create(from)
	local view = MoveToView.new()
	if view:initView(from) == false then
		return nil
	end
  	return view
end

function MoveToView:initView(from)
    if self:init(true, 0) == false then
        Dprint("MoveToView init error")
        return false    
    end

	self:setHDPanelFlag(true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 9, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 306, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_MoveToView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("MoveToView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    self:addChild(nodeccb)

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    registerNodeEventHandler(self)
    self:registerTouchFuncs()

    -- local function onTouch(eventType, x, y)  
    --     if eventType == "began" then  
    --         return self:onTouchBegan(x, y)  
    --     elseif eventType == "moved" then  
    --         return self:onTouchMoved(x, y)  
    --     else
    --         return self:onTouchEnded(x, y)  
    --     end
    -- end
    -- self.m_touchlayer:setTouchEnabled(true)
    -- self.m_touchlayer:registerScriptTouchHandler(onTouch)
    -- self.m_touchlayer:setSwallowsTouches(true)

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

function MoveToView:onEnter()
    -- registerScriptObserver(self, self.getDataBack, FavoriteListController.MSG_WORLD_FAVO_GET)  -- 获取数据更新
    -- registerScriptObserver(self, self.onUpdateDelItem, OndeItemSelectNotifyKey)   --点击选中删除数据通知
end

function MoveToView:onExit()
    -- unregisterScriptObserver(self, FavoriteListController.MSG_WORLD_FAVO_GET)
    -- unregisterScriptObserver(self, OndeItemSelectNotifyKey)  
    -- CCUserDefault:sharedUserDefault():setIntegerForKey("Favor_open_num", self.openIndex - 1);
end

function MoveToView:onTouchBegan(x, y)
    dump(" ")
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

function MoveToView:onTouchMoved(x, y)

end

function MoveToView:onTouchEnded(x, y)
    if self.touchType == 1 and not isTouchInside(self.m_touchNode, x, y) then
        self:closeSelf()
    end
end

function MoveToView:initViewData()

    self.m_input:setString(getLang("108528"))   	-- //输入坐标
    self.m_xLabel:setString(getLang("108529"))	-- X:
    self.m_yLabel:setString(getLang("108530"))	-- Y:
    CCCommonUtilsForLua:setButtonTitle(self.m_GotoBtn, getLang("119069"))

    local world = WorldController:call("getInstance")
    local lastInputX = world:getProperty("lastInputX")
    local lastInputY = world:getProperty("lastInputY")
    local lastInputZ = world:getProperty("lastInputZ")
    local uiComponent = UIComponent:call("getInstance")

    -- x:
    self.m_xEdit = self:createEditBox(self.m_xNode, "01_24.png", 4)
    if lastInputX ~= -1 then
        self.m_xEdit:setText(tostring(lastInputX))
    else
        self.m_xEdit:setText(tostring(uiComponent:getProperty("m_xCoordText"):call("getString")))
        -- dump("lastInputX1 is: "..uiComponent:getProperty("m_xCoordText"):call("getString"))
    end

    -- y:
    self.m_yEdit = self:createEditBox(self.m_yNode, "01_24.png", 4)
    if lastInputY ~= -1 then
        self.m_yEdit:setText(tostring(lastInputY))
    else
        self.m_yEdit:setText(tostring(uiComponent:getProperty("m_yCoordText"):call("getString")))
        -- dump("lastInputY1 is: "..uiComponent:getProperty("m_yCoordText"):call("getString"))
    end

    -- z:
    self.m_zEdit = self:createEditBox(self.m_zNode, "01_24.png", 4)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if  lastInputZ ~= -1 and (serverType < ServerType.SERVER_BATTLE_FIELD) then
        self.m_zEdit:setText(tostring(lastInputZ))
    else
        self.m_zEdit:setText(tostring(GlobalDataCtr.getCurServerId()))
        -- dump("lastInputZ1 is: "..GlobalDataCtr.getCurServerId())
    end


    if not CCCommonUtilsForLua:call("isServerCrossOpen") then
        self.m_zEdit:setVisible(false)
        self.m_input:setPositionY(self.m_input:getPositionY() - 50)
    else
        self.m_kingdom1:setString(getLang("108755"))   -- 王国：
        setMaxScaleXByWidth(self.m_kingdom1, 110)
    end

    local inCrossMap = world:call("isInCrossMap")
    local ctManager = require("game.crossThrone.CrossThroneManager") 
    self.isDespotServer = ctManager:isDespotServer()
   
    if self.isDespotServer then
        self.m_kingdom1:setAnchorPoint(cc.p(0.5,0.5))
        self.m_kingdom1:setPositionX(0)
        self.m_kingdom1:setString(ctManager:getDespotCastleNameByServerId())
        self.m_zEdit:setVisible(false)
        self.m_zEdit:setEnabled(false)
    elseif inCrossMap then
        if serverType == ServerType.SERVER_BATTLE_FIELD then
            self.m_kingdom1:setAnchorPoint(cc.p(0.5,0.5))
            self.m_kingdom1:setPositionX(0)
            self.m_kingdom1:setString(getLang("138038"))
            self.m_zEdit:setVisible(false)
            self.m_zEdit:setEnabled(false)

        elseif serverType == ServerType.SERVER_DRAGON_BATTLE then
            self.m_kingdom1:setAnchorPoint(cc.p(0.5,0.5))
            self.m_kingdom1:setPositionX(0)
            self.m_kingdom1:setString(getLang("140001"))
            self.m_zEdit:setVisible(false)
            self.m_zEdit:setEnabled(false)

        elseif serverType == ServerType.SERVER_NEUTRAL_LAND then
            self.m_kingdom1:setAnchorPoint(cc.p(0.5,0.5))
            self.m_kingdom1:setPositionX(0)
            self.m_kingdom1:setString(getLang("165160"))
            self.m_zEdit:setVisible(false)
            self.m_zEdit:setEnabled(false)
        elseif serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
            self.m_kingdom1:setAnchorPoint(cc.p(0.5,0.5))
            self.m_kingdom1:setPositionX(0)
            self.m_kingdom1:setString(getLang("52133111"))
            self.m_zEdit:setVisible(false)
            self.m_zEdit:setEnabled(false)
        end
    elseif self.m_from == 1 then
        self.m_kingdom1:setAnchorPoint(cc.p(0.5,0.5))
        self.m_kingdom1:setPositionX(0)
        self.m_kingdom1:setString(getLang("108528"))
        self.m_input:setString(getLang("146359"))
        self.m_zEdit:setVisible(false)
        self.m_zEdit:setEnabled(false)
    end
end

function MoveToView:createEditBox(baseNode, pic, maxLength)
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
        dump("editCB pSender is: " ..tostring(pSender))
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(editBox)

        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            -- self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    return editBox
end

function MoveToView:editBoxReturn(editBox)
    local reEdit = false
    local value = tonumber(editBox:getText())
    self.m_editOpen = false
    if value == nil then
        return 
    end
    if editBox == self.m_xEdit then
        if value >= _tile_count_x then
            value = _tile_count_x - 1
            reEdit = true
        elseif value < 0 then
            value = 0
            reEdit = true
        end
    elseif editBox == self.m_yEdit then
        if value >= _tile_count_y then
            value = _tile_count_y - 1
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

function MoveToView:keyPressedBtnGoto()
    -- self.m_GotoBtn:setEnabled(false)
    if self.m_editOpen then
        self.m_editOpen = false
        return
    end

    local x = tonumber(self.m_xEdit:getText())
    local y = tonumber(self.m_yEdit:getText())
    local z = tonumber(self.m_zEdit:getText())
    dump("x:"..x.." y:"..y.." z:"..z)

    local currentMapType = WorldController:call("getInstance"):getProperty("currentMapType")
    dump(currentMapType, "currentMapType is: ")

    local maxX = WorldController:call("getInstance"):call("getMapXByType",currentMapType)
    local maxY = WorldController:call("getInstance"):call("getMapYByType",currentMapType)
    dump(maxX, "maxX is: ")
    dump(maxY, "maxY is: ")

    if x >= maxX or y >= maxY then
        return
    end
    local zFlag = false
    if z ~= GlobalDataCtr.getCurServerId() then
        local m_serverListMap = WorldController:call("getInstance"):getProperty("m_serverListMap")
        dump(m_serverListMap, "m_serverListMap is: ")
        if m_serverListMap and m_serverListMap[z] then
            zFlag = true
        end
    else
        zFlag = true
    end

    if not zFlag then
        self.m_hintText:setString(getLang("108757"))
        self.m_GotoBtn:setEnabled(true)
        return
    end

    if not self.isDespotServer then
        WorldController:call("getInstance"):setProperty("lastInputX", x)
        WorldController:call("getInstance"):setProperty("lastInputY", y)
        WorldController:call("getInstance"):setProperty("lastInputZ", z)
    end

    if self.m_from == 1 then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if (playerInfo:call("isInSelfServer")) then
            local point = WorldController:call("getInstance"):call("getIndexByPoint", cc.p(x, y))
            LuaController:call("gotoWorldTile", cc.p(x, y))
        end
    else
        local worldMapView = WorldMapView:call("instance")
        if worldMapView then
            WorldMapView:call("gotoTilePoint1", cc.p(x, y), z, false)
        end
    end

   -- PopupViewController:call("removePopupView", self)
     PopupViewController:call("removePopupView", self, false)
end

function MoveToView:onFavoriteBtnClick()
    if self.m_editOpen then
        self.m_editOpen = false
        return
    end

    PopupViewController:call("removePopupView", self)
    local view = Drequire("game.WorldMapView.FavoriteListView").create()
    PopupViewController:addPopupInView(view)
end
return MoveToView

