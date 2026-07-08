--checkbox
function global_checkBoxPress(widget,event)
    local curState = widget:isSelected()
    if curState == true then
        widget:setSelected(false);
        widget:setHighlighted(false)
    else
        widget:setSelected(true);
        widget:setHighlighted(true)
    end
end
--tabbutton
function global_tabButtonPress(widget,event)
	if(not widget:isEnabled()) then
	    return
	end
    widget:setEnabled(false);
    local targetName = widget:getTargetName();
    local parentNode = widget:getParent();
    local childTable = parentNode:getChildren();
    for i = 1,#childTable do
    	if tolua.type(childTable[i]) == "cc.Layer" and childTable[i]:getEditorName() == targetName then
    		--设置Layer显示
    		tolua.cast(childTable[i],"cc.Layer"):onShow(true);
    	elseif tolua.type(childTable[i]) == "cc.ControlButton" and childTable[i]:getEditorName() ~= widget:getEditorName() then
    		local button = tolua.cast(childTable[i],"cc.ControlButton");
    	    if(button.getCheckGroupId ~= nil and button:getCheckGroupId() == widget:getCheckGroupId()) then
    	    	--设置button并将button绑定的Layer关闭
    	    	tolua.cast(childTable[i],"cc.ControlButton"):setEnabled(true);
    		    local otherTargetName = button:getTargetName();
                for j = 1,#childTable do
    	            if childTable[j]:getEditorName() == otherTargetName then
    		            tolua.cast(childTable[j],"cc.Layer"):onShow(false);
    	            end
                end
    	    end
    	end
    end
end
--combobox
function global_comboboxPress(widget,event)
    local targetName = widget:getTargetName();
    local parentNode = widget:getParent();
    local childTable = parentNode:getChildren();
    for i = 1,#childTable do
        if tolua.type(childTable[i]) == "cc.Layer" and childTable[i]:getEditorName() == targetName then
            local menuListLayer = tolua.cast(childTable[i],"cc.Layer")
            comboboxUpdate(widget)
            if menuListLayer:isVisible() == true then
                menuListLayer:onShow(false);
            else
                menuListLayer:onShow(true);
            end
            break
        end
    end
end

function comboboxUpdate(widget)
    local targetName = widget:getTargetName();
    local parentNode = widget:getParent();
    local btnx,btny = widget:getPosition()
    local btnSize = widget:getContentSize()
    local childTable = parentNode:getChildren();
    for i = 1,#childTable do
        if tolua.type(childTable[i]) == "cc.Layer" and childTable[i]:getEditorName() == targetName then
            local menuListLayer = tolua.cast(childTable[i],"cc.Layer")
            local menuChildTable = menuListLayer:getChildren()
            local layerWidth = 0
            local layerHeight = 0
            for j = 1,#menuChildTable do
                local itemSize =  menuChildTable[j]:getContentSize()
                local itemWidth = itemSize.width
                local itemHeight = itemSize.height
                if itemWidth > layerWidth then
                    layerWidth = itemWidth
                end
                layerHeight = layerHeight + itemHeight
            end
            menuListLayer:setContentSize(layerWidth,layerHeight)
            local displaySize = cc.Director:getInstance():getWinSizeInPixels()
            local downPos = true
            if btny - layerHeight < 0 then
                menuListLayer:setPosition(btnx,btny + btnSize.height)
                downPos = false
            else
                menuListLayer:setPosition(btnx,btny - layerHeight)
            end
            local menuItemPosy = 0
            if downPos == true then
                menuItemPosy = layerHeight
            end
            for j = 1,#menuChildTable do
                local itemSize =  menuChildTable[j]:getContentSize()
                local itemHeight = itemSize.height
                
                if downPos == true then
                    menuItemPosy = menuItemPosy - itemHeight
                    menuChildTable[j]:setPosition(0,menuItemPosy)
                else
                    menuChildTable[j]:setPosition(0,menuItemPosy)
                    menuItemPosy = menuItemPosy + itemHeight
                end

            end
        end
        break
    end
end

function global_comboboxAddItem(widget,text)
    local targetName = widget:getTargetName();
    local parentNode = widget:getParent();
    local childTable = parentNode:getChildren();
    for i = 1,#childTable do
        if tolua.type(childTable[i]) == "cc.Layer" and childTable[i]:getEditorName() == targetName then
            local menuListLayer = tolua.cast(childTable[i],"cc.Layer")
            local menuItem = cc.ControlButton:create()
            menuListLayer:addChild(menuItem)
            menuItem:setContentSize(widget:getContentSize())
        end
    end
end
--radiobutton
function global_radioButtonPress(widget,event)
    if(not widget:isEnabled()) then
        return
    end
    widget:setEnabled(false);
    local targetName = widget:getTargetName();
    local parentNode = widget:getParent();
    local childTable = parentNode:getChildren();
    for i = 1,#childTable do
        if tolua.type(childTable[i]) == "cc.ControlButton" and childTable[i]:getEditorName() ~= widget:getEditorName() then
            local button = tolua.cast(childTable[i],"cc.ControlButton");
            if(button.getCheckGroupId ~= nil and button:getCheckGroupId() == widget:getCheckGroupId()) then
                tolua.cast(childTable[i],"cc.ControlButton"):setEnabled(true);
            end
        end
    end
end

function getGuideNodeByKey(key)
    
    -- [awen-lvliang] 获取UiComoentLuaLayer中的引导node
    local node = UiCompoentControoller.getGuideNodeByKey(key)
    if node then
        return node
    end
    node = NightCityController:getInstance():getGuideNodeByKey(key)
    if node then
        return node
    end

    if isFunOpenByKey("FunBuildBtnsView_lua") then
        node = require("game.buildingBtns_v2021.BuildingBtnManager").getInstance():getGuideNodeByKey(key)
    else
        node = require("game.buildingBtns.BuildingBtnManager").getInstance():getGuideNodeByKey(key)
    end

    if node then return node end

    local curView = PopupViewController:call("getCurrentPopupView")
    if curView == nil then
        return nil
    end

    local aniComplete = curView:call("isAniComplete")
    if aniComplete == false then
        return nil
    end

    if curView.getGuideNode == nil then
        return nil
    end

    return curView:getGuideNode(key)
end

function isCurrentViewIsSpecified(key)
    local curView = PopupViewController:call("getCurrentPopupView")
    if curView and curView.__cname and curView.__cname == key then
        return true
    else
        return false
    end
end

function getArenaInfo(params)
    local uid = params.uid
    MyPrint("getArenaInfo uid is "..uid)
    local dict = CCDictionary:create()
    local arr = ArenaController.getInstance().side
    local found = false
    for i=1,#arr do
        if arr[i].uid == uid then
            MyPrint("found")
            dict:setObject(CCString:create(arr[i].side), "side")
            found = true
            break
        end
    end
    if not found then
        MyPrint("not found")
        dict:setObject(CCString:create("-1"), "side")
    end
    return dict
end

function getIsMyArenaSide(params)
    local uid = params.uid
    MyPrint("getIsMyArenaSide uid is "..uid)
    local dict = CCDictionary:create()
    local arr = ArenaController.getInstance().side

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local mySide = -1
    for i=1,#arr do
        if arr[i].uid == myUid then
            mySide = tonumber(arr[i].side)
            break
        end
    end

    local ret = "0"
    for i=1,#arr do
        if arr[i].uid == uid then
            if tonumber(arr[i].side) == mySide then
                ret = "1"
            end
            break
        end
    end
    dict:setObject(CCString:create(ret), "result")
    return dict
end

function YesNoDialog2(title, content, okCallback, params)
    local view = Drequire('game.CommonPopup.YesNoDialog2').create(title, content, okCallback, params)
	PopupViewController:addPopupView(view)	
end

function YesNoDialog5(title, content, okCallback, params)
    local view = Drequire('game.CommonPopup.YesNoDialog5').create(title, content, okCallback, params)
	PopupViewController:addPopupView(view)	
end

function YesNoDialogExp(title, content, okCallback, params)
    local view = Drequire('game.CommonPopup.YesNoDialogExp').create(title, content, okCallback, params)
	PopupViewController:addPopupView(view)	
end

local __isLowView = nil
local __defaultSize = nil
-- CCSize(640, 1136)
-- 获取低矮分辨率情况
function getIsLowView()
    -- 先写死true，后续需要调整为调用C
    if ____isLowView == nil then
        __isLowView = CCCommonUtilsForLua:call("getIsLowView")
    end
    return __isLowView
end

function getWinSize()
    if __defaultSize == nil then
        if getIsLowView() then
            __defaultSize = CCSize(640, 1136)
        else
            __defaultSize = cc.Director:getInstance():getIFWinSize()
        end
    end
    return __defaultSize
end

function setLowViewScale(view)
    if getIsLowView() then
        local scaleNum = cc.Director:getInstance():getIFWinSize().height / 1136
        view:setScale(scaleNum)
        view:setAnchorPoint(ccp(0.5, 0))
        -- view:setPosition(cc.p(winSize.width / 2, 0))
        if view.ui.m_bgLayer then
            view.ui.m_bgLayer:setScaleX(1 / scaleNum)
        end
    end
end