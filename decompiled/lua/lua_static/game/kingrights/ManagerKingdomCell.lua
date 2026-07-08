local ManagerKingdomCell = class("ManagerKingdomCell", cc.TableViewCell)

function ManagerKingdomCell:create(params)
    local view = ManagerKingdomCell.new()
    Drequire("game.kingrights.ManagerKingdomCell_ui"):create(view, 0)
    view:initCell(params)
    return view
end

function ManagerKingdomCell:initCell(params)
    self.m_params = params
    self.m_resIndex = -1
    self.m_chTime = -1
    self.showArea = params.showArea
    self.canClickArea = true
    self:initTouchLayer()
end

function ManagerKingdomCell:initTouchLayer()
    local touchLayer = cc.Layer:create()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
    self:addChild(touchLayer)
end

function ManagerKingdomCell:refreshCell( idx, info )
    self.m_data = info
    local cellType = info.cellType
    self.cellType = cellType
    self.ui.m_titleNode:setVisible(cellType == 0)
    self.ui.m_node1:setVisible(cellType == 1)
    self.ui.m_node2:setVisible(cellType == 2)
    self.ui.m_resNodes:setVisible(cellType == 3)

    if cellType == 0 then
        self.ui.m_subTitleTxt:setString(info.subTitle)
    elseif cellType == 1 then
        self:refreshCellByType(cellType)
    elseif cellType == 2 then
        self:refreshCellByType(cellType)
    elseif cellType == 3 then
        self:refreshResCell()
    end
end

function ManagerKingdomCell:refreshCellByType(_cellType)
    local list = self.m_data.list
    for i = 1, 4 do
        local fixStr = _cellType .. "_" .. i
        local node = self.ui["m_node" .. fixStr]
        local info = list[i]
        local isShow = not table.isNilOrEmpty(info)
        if isShow then
            self.ui["m_officalsTxt" .. fixStr]:setString(getLang(info.name))
            local iconStr = ""
            local nameStr = ""
            local uid = info.uid or ""
            if uid == "" then
                nameStr = _lang("110077")
                iconStr = info.icon .. ".png"
            else
                if info.abbr == "" then
                    nameStr = string.format("(%s)", info.abbr)
                end
                nameStr = nameStr .. info.playerName
                if (string.len(nameStr) > 10) then
                    nameStr = CCCommonUtilsForLua:call("subStrByUtf8", name, 0, 10)
                    nameStr = nameStr .. "..."
                end
                iconStr = info.playerIcon .. ".png"
            end
            self.ui["m_nameTxt".. fixStr]:setString(nameStr)
            
            local picVer = tonumber(info.picVer)
            local headNode = self.ui["m_iconNode" .. fixStr]
            headNode:removeAllChildren()
            if _cellType == 1 then
                local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.playerIcon, info.picfraId, picVer, 75)
                headNode:addChild(head)
            elseif  _cellType == 2 then
                local pic = CCLoadSprite:call("createSprite",iconStr)
                CCCommonUtilsForLua:call('setSpriteMaxSize', pic, 75, true)
                headNode:addChild(pic)
                if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
                    local m_headImgNode = HFHeadImgNode:call("create")
                    m_headImgNode:call("initHeadImgUrl2",headNode,CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),1.0,75,true)
                end
            end
        end
        node:setVisible(isShow)
    end
end

function ManagerKingdomCell:refreshResCell()
    self.m_resIndex = self.m_data.resIndex or -1
    self.m_chTime = self.m_data.chTime or -1

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_modifyBtn, _lang("110035"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_changeBtn, _lang("110091"))
    self.ui.m_changeBtn:setSwallowsTouches(false)
    self.ui.m_modifyBtn:setSwallowsTouches(false)
    self.ui.m_woodBtn:setSwallowsTouches(false)
    self.ui.m_foodBtn:setSwallowsTouches(false)
    self.ui.m_ironBtn:setSwallowsTouches(false)
    self.ui.m_stoneBtn:setSwallowsTouches(false)

    self:refreshRes(self.m_resIndex)
end

function ManagerKingdomCell:updCellData(data)
    if data.resIndex then
        self.m_resIndex = data.resIndex
    end
    if data.chTime then
        self.m_chTime = data.chTime
    end
end

function ManagerKingdomCell:onResClick(pSender, event)
    local tag = pSender:getTag()
    local arr = {WorldResourceType.Wood, WorldResourceType.Food, WorldResourceType.Iron, WorldResourceType.Stone}
    if not arr[tag] then return end
    self:refreshRes(arr[tag])
end

function ManagerKingdomCell:refreshRes(index)
    self.m_resIndex = index
    self.ui.m_woodBtn:setEnabled(index ~= WorldResourceType.Wood)
    self.ui.m_foodBtn:setEnabled(index ~= WorldResourceType.Food)
    self.ui.m_ironBtn:setEnabled(index ~= WorldResourceType.Iron)
    self.ui.m_stoneBtn:setEnabled(index ~= WorldResourceType.Stone)

    local now = WorldController:call("getInstance"):call("getTime")
	local gapTime = (self.m_chTime - now)/1000
    local state = (index >= 0 and gapTime < 0) and true or false
    self.ui.m_modifyBtn:setEnabled(state)
end

function ManagerKingdomCell:checkResTime()
    if self.cellType ~= 3 then return end

    local now = WorldController:call("getInstance"):call("getTime")
	local gapTime = (self.m_chTime - now)/1000
    self.ui.m_modifyBtn:setEnabled(gapTime <= 0)
    if gapTime > 0 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_modifyBtn, CC_SECTOA(gapTime))
    else
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
    end
end

function ManagerKingdomCell:onModifyClick(pSender, event)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType >= ServerType.SERVER_BATTLE_FIELD then
		YesNoDialog:show(getLang("138064")) 
		return
	end
	if CCCommonUtilsForLua:call("isKuaFuWangZhan") then
		YesNoDialog:show(getLang("170048"))
		return
	end
    if self.m_resIndex < 0 then -- 没有选择
        return
    end

    local dic1 = CCDictionary:create()
    dic1:setObject(CCInteger:create(self.m_resIndex), "resIndex")
    CCSafeNotificationCenter:call("postNotification", "MSG_KINGDOM_REQEXEC", dic1)
    self.ui.m_modifyBtn:setEnabled(false)
end

function ManagerKingdomCell:updCanClickArea(dict)
    local tbl = dictToLuaTable(dict)
    self.canClickArea = tbl.canClickArea == "1"
end

function ManagerKingdomCell:onTouchBegan(x, y)
    self.startTouchPt = cc.p(x, y)
    if (self.cellType == 1 or self.cellType == 2) and isTouchInside(self.showArea, x, y) and self.canClickArea then
        for i = 1, 4 do
            local clickArea = self.ui["m_clickArea" .. self.cellType .. "_" .. i]
            if isTouchInside(clickArea, x, y) then
                local cellBg = self.ui["m_cellBg" .. self.cellType .. "_" .. i]
                cellBg:setColor(ccc3(128,128,128))
                return true
            end
        end
    end
    return false
end

function ManagerKingdomCell:onTouchMoved(x, y)
end

function ManagerKingdomCell:onTouchEnded(x, y)
    local function resetCellBg()
        if self.cellType == 1 or self.cellType == 2 then
            for i = 1, 4 do
                local cellBg = self.ui["m_cellBg" .. self.cellType .. "_" .. i]
                cellBg:setColor(ccc3(255,255,255))
            end
        end
    end
    resetCellBg()
    if not self.canClickArea then return end
    if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > 30 then
		return 
	end
    if self.cellType == 1 or self.cellType == 2 then
        local touchIdx = -1
        for i = 1, 4 do
            local clickArea = self.ui["m_clickArea" .. self.cellType .. "_" .. i]
            if isTouchInside(clickArea, x, y) then
                touchIdx = i
            end
        end
        if touchIdx>0 then
            SoundController:call("playEffects", Music_Sfx_click_button)

            local list = self.m_data.list
            local info = list[touchIdx]
            if info then
                local infoDict = luaTableToDict(info)
                local manager = self.m_data.manager==false and 0 or 1
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("KingdomRemoveAppointView"), "name")
                dict:setObject(infoDict, "info")
                dict:setObject(CCInteger:create(manager), "manager")
                dict:setObject(CCString:create(tostring(self.m_data.serverId)), "serverId")
                LuaController:call("openPopViewInLua", dict)
            end
        end
    end
end

function ManagerKingdomCell:onEnter()
    if self.m_chTime and self.m_chTime > 0 then
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
        self.entry = scheduleLuaScriptFunc(self, self.checkResTime)
        self:checkResTime()
    end
    registerScriptObserver(self, self.updCanClickArea, "KingRightsViewTab")
end

function ManagerKingdomCell:onExit()
    unregisterScriptObserver(self, "KingRightsViewTab")
end

function ManagerKingdomCell:onClickReward()
    self.ui.m_getBtn:setEnabled(false)
    self.ctrl:reqGetTaskReward(self.m_data.taskId)
end

return ManagerKingdomCell