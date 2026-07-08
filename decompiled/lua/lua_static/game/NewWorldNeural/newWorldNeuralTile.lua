--[[
  newWorldNeuralTile — NEUTRAL_OP 大地图建筑
  枚举见 NewWorldNeuralController.OpState；按 opState 分派到各阶段 UI 函数（自填）
]]

local NewWorldNeuralController = require("game.NewWorldNeural.NewWorldNeuralController")
local fk = NewWorldNeuralController.FieldKey
local OpState = NewWorldNeuralController.OpState

local newWorldNeuralTile = class("newWorldNeuralTile", cc.Layer)

local function normalizePngName(name)
    name = tostring(name or "")
    if name ~= "" and not string.find(name, "%.png$") then
        name = name .. ".png"
    end
    return name
end

local function isTileAlive(tile)
    return tile
        and not tolua.isnull(tile)
        and tile.m_isTileAlive
        and tile.ui
        and tile.ui.m_pHead
        and not tolua.isnull(tile.ui.m_pHead)
end

function newWorldNeuralTile:create(index, luaMap,cityInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local view = newWorldNeuralTile.new()
    utils.getExtendClass("Template_ui"):create(view, "newWorldNeuralTile.ccbi", 0, nil, true)
    if view:initNode(index, luaMap,cityInfo) then
        return view
    end
end

function newWorldNeuralTile:ctor()
    registerNodeEventHandler(self)
    self.m_opState = nil
    self.cityIndex = nil
    self.luaMap = nil
    self.m_occupyHeadRequestUid = nil
    self.m_occupyHeadInfoCache = nil
    self.m_worldDetailHeadRequested = false
    self.m_isTileAlive = true
end

function newWorldNeuralTile:initNode(index, luaMap,cityInfo)
    self.cityIndex = index
    self.luaMap = luaMap
    self.configData  =  NewWorldNeuralController:getBuildInfo(luaMap.opConfigId)
	self.cityInfo = cityInfo
    if not self.configData then
       return false 
    end
    self:createBuildingView()
    local st = tonumber(luaMap and luaMap[fk.opState])
    self:refreshUiByOpState(st)
    return true
end

function newWorldNeuralTile:createBuildingView()

	local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(self.configData.pic..".png")
    if frame then
		self.ui.m_nodeCity:removeAllChildren()
        local icon = cc.Sprite:createWithSpriteFrame(frame)
		icon:setAnchorPoint(cc.p(0.5,0))
		self.ui.m_nodeCity:addChild(icon)
	end 
    
	self.ui.m_lblName:setString(getLang(self.configData.name))
	
end 
function newWorldNeuralTile:createNoHead()
	 self.ui.m_pNodeHead:removeAllChildren()
     
	local bg1 =  CCLoadSprite:createSprite("AbyssWar_touxxiangdi.png")
     self.ui.m_pNodeHead:addChild(bg1)

	local head = CCLoadSprite:call("createSprite", "g044.png")
	CCCommonUtilsForLua:call("setSpriteMaxSize", head, 95, true)
	 self.ui.m_pNodeHead:addChild(head)
	self.ui.m_pNodeHead:setScale(0.9)
end

--- 判断是否应展示奖励气泡：hasFirstControlled 不为 1 时展示
function newWorldNeuralTile:shouldShowRewardBubble()
    local hasFirstControlled = tonumber(self.luaMap and self.luaMap.hasFirstControlled)
    return hasFirstControlled ~= 1
end

--- 奖励气泡：背景不变，图标用 nianyefan_box 宝箱；整体左右晃动
function newWorldNeuralTile:createRewardBubble()
    if not self.ui or not self.ui.m_pHead or tolua.isnull(self.ui.m_pHead) then
        return
    end
    self.ui.m_pHead:stopAllActions()
    self.ui.m_pHead:removeAllChildren()
    self.ui.m_pHead:setRotation(0)

    local bg = CCLoadSprite:createSprite("Common666_res_btn.png")
    bg:setScale(1.4)
    self.ui.m_pHead:addChild(bg)

    local icon = CCLoadSprite:call("createSprite", "nianyefan_box.png")
    if icon then
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 74, true)
        self.ui.m_pHead:addChild(icon)
    end
    self.ui.m_pHead:setScale(0.9)

    local rt0 = cc.RotateTo:create(0.01, 0)
    local rt1 = cc.RotateBy:create(0.1, 15)
    local rt2 = cc.RotateBy:create(0.1, -30)
    local rt3 = cc.RotateBy:create(0.1, 22)
    local rt4 = cc.RotateBy:create(0.1, -14)
    local rt5 = cc.RotateBy:create(0.1, 7)
    local dt  = cc.DelayTime:create(2)
    local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, dt)
    self.ui.m_pHead:runAction(cc.RepeatForever:create(seq))
end
function newWorldNeuralTile:createHead(u_info)
     --头像
    if not isTileAlive(self) then
        return
    end
    local u_info = u_info
    self.ui.m_pHead:removeAllChildren()

    local pic = u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end

    local picVer = tonumber(u_info.picVer or 0)
    local uid = u_info.uid
    local picfraId = u_info.picfraId or ""
    if tonumber(picfraId) then
        picfraId = CCCommonUtilsForLua:call("getPropById", tostring(picfraId), "frameID")
    end


	local head = CCCommonUtilsForLua:call("makeUserHeadIcon",uid, pic, picfraId,picVer, 95)
    local bg = CCLoadSprite:createSprite("Common666_lingzhuzhuangbei_cheng.png")
    if bg then
        CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 105, true)
        self.ui.m_pHead:addChild(bg, 0)
    end
	self.ui.m_pHead:addChild(head, 1)
   
    
	self.ui.m_pHead:setScale(0.8)
end

function newWorldNeuralTile:clearOccupyHead()
    self.m_occupyHeadInfoCache = nil
    self.m_occupyHeadRequestUid = nil
    if self.ui and self.ui.m_pHead and not tolua.isnull(self.ui.m_pHead) then
        self.ui.m_pHead:stopAllActions()
        self.ui.m_pHead:removeAllChildren()
        if self:shouldShowRewardBubble() then
            self:createRewardBubble()
        end
    end
end

function newWorldNeuralTile:getOccupyPlayerUid()
    if self.luaMap and self.luaMap.ownerId and self.luaMap.ownerId ~= "" then
        return self.luaMap.ownerId
    end

    if not self.cityInfo then
        return nil
    end

    local playerInfo = self.cityInfo:getProperty("playerInfo")
    local playerName = self.cityInfo:getProperty("playerName")

    if playerName and playerName ~= "" then
        local players = WorldController:call("getInstance"):getProperty("m_playerInfo")
        local pInfo = players and players[playerName]
        if pInfo then
            return pInfo:getProperty("userUid")
        end
    end

    if playerInfo then
        return playerInfo:getProperty("userUid")
    end
    return nil
end

function newWorldNeuralTile:isNeutralOpTile()
    return self.cityInfo and self.cityInfo:getProperty("luaType") == WorldCityType.NEUTRAL_OP
end

function newWorldNeuralTile:requestOccupyHeadInfo(uid)
    if not uid or uid == "" then
        return
    end

    self.m_occupyHeadRequestUid = uid
    utils.requestServer("get.user.info", {{"uid", CCString:create(uid)}}, nil, function(tbl)
        if not isTileAlive(self) or self.m_occupyHeadRequestUid ~= uid then
            return
        end
        if not tbl or tbl.errorCode then
            return
        end

        local headInfo = {
            uid = tbl.uid or tbl.playerId or uid,
            pic = tbl.pic,
            picfraId = tbl.picfraId,
            picVer = tbl.picVer or 0,
        }
        self.m_occupyHeadInfoCache = headInfo
        self:createHead(headInfo)
    end)
end

function newWorldNeuralTile:requestWorldDetailForHead()
    if self.m_worldDetailHeadRequested or not self:isNeutralOpTile() then
        return
    end
    self.m_worldDetailHeadRequested = true

    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local serverId = self.cityInfo:getProperty("tileServerId")
    local requestIndex = self.cityIndex
    local cmd = WorldDetailCommand:create(requestIndex, serverId, function(data)
        if not isTileAlive(self) or self.cityIndex ~= requestIndex or not self:isNeutralOpTile() then
            return
        end
        self.m_worldDetailHeadRequested = false
        local uid = data and (data.uid or data.ownerId or data.playerId)
        if not uid or uid == "" then
            self:clearOccupyHead()
            return
        end
        self:requestOccupyHeadInfo(uid)
    end)
    cmd:send()
end

function newWorldNeuralTile:refreshOccupyHead()
    if not isTileAlive(self) then
        return
    end
    self.ui.m_pHead:stopAllActions()
    self.ui.m_pHead:removeAllChildren()
    local aid = self.cityInfo and self.cityInfo:getProperty("allianceId")
    if not aid or aid == "" then
        self:clearOccupyHead()
        return
    end
    local st = tonumber(self.luaMap and self.luaMap[fk.opState])
    if st == OpState.OpenUnclaimed or st == OpState.CreateBuilding then
        self:clearOccupyHead()
        return
    end

    local uid = self:getOccupyPlayerUid()
    if uid and uid ~= "" and self.m_occupyHeadInfoCache and self.m_occupyHeadInfoCache.uid == uid then
        self:createHead(self.m_occupyHeadInfoCache)
        return
    end
    self:requestWorldDetailForHead()
end

local ALLIANCE_FLAG_DISPLAY_SIZE = 40

local function getCityInfoProperty(cityInfo, key)
    if not cityInfo then
        return ""
    end
    if cityInfo.getProperty then
        return cityInfo:getProperty(key) or ""
    end
    return cityInfo[key] or ""
end

function newWorldNeuralTile:setAllianceDisplay(abbr, name, flagName, showFlag)
    local lbl = self.ui.m_lblAbr
    local host = self.ui.m_openClose
    if not lbl then
        return
    end

    abbr = tostring(abbr or "")
    name = tostring(name or "")
    local displayName = ""
    if abbr ~= "" and name ~= "" then
        displayName = "[" .. abbr .. "]" .. name
    elseif name ~= "" then
        displayName = name
    elseif abbr ~= "" then
        displayName = "[" .. abbr .. "]"
    end
    if displayName == "" then
        -- 无联盟占据：以前隐藏联盟信息，现改为展示“无人占领”（lang 110090）
        if host then
            host:setVisible(true)
            if host.getChildByTag and host:getChildByTag(10001) then
                host:removeChildByTag(10001)
            end
        end
        lbl:setVisible(true)
        lbl:setString(getLang("110090"))
        lbl:setPositionX(0)
        lbl:setColor(utils.c3bFromColorKey("FFFFFF"))
        return
    end

    if host then
        host:setVisible(true)
    end
    lbl:setVisible(true)
    lbl:setString(displayName)
    lbl:setPositionX(0)

    local lblColor = utils.c3bFromColorKey("FFFFFF")
    local occAid = getCityInfoProperty(self.cityInfo, "allianceId")
    if occAid == "" then
        occAid = getCityInfoProperty(self.cityInfo, "m_aArea_id")
    end
    occAid = tostring(occAid or "")
    local myAid = tostring(PlayerInfoController:getAllianceId() or "")
    if occAid ~= "" and occAid ~= "0" and myAid ~= "" and occAid == myAid then
        lblColor = utils.c3bFromColorKey("12C326")
    end
    lbl:setColor(lblColor)

    if host and host.getChildByTag and host:getChildByTag(10001) then
        host:removeChildByTag(10001)
    end
    if not host or not showFlag then
        return
    end

    flagName = normalizePngName(flagName)
    if flagName == "" then
        flagName = "Allance_flay.png"
    end
    local flag = AllianceFlagPar:call("create", flagName)
    flag = tolua.cast(flag, "cc.Node")
    if flag then
        local labelY = lbl:getPositionY()
        local labelSize = lbl:getContentSize()
        local labelAnchor = lbl:getAnchorPoint()
        local labelScaleX = lbl:getScaleX()
        local flagSize = flag:getContentSize()
        local fw = (flagSize and flagSize.width and flagSize.width > 0) and flagSize.width or ALLIANCE_FLAG_DISPLAY_SIZE
        local fh = (flagSize and flagSize.height and flagSize.height > 0) and flagSize.height or ALLIANCE_FLAG_DISPLAY_SIZE
        local scale = math.min(ALLIANCE_FLAG_DISPLAY_SIZE / fw, ALLIANCE_FLAG_DISPLAY_SIZE / fh)
        local flagW = fw * scale
        local labelLeftX = lbl:getPositionX() - labelSize.width * labelScaleX * labelAnchor.x
        local gap = 2
        flag:setTag(10001)
        flag:setScale(scale)
        flag:setPosition(labelLeftX - gap - flagW * 0.5, labelY)
        host:addChild(flag)
    end
end

--- 与 NewWorldNeuralDetails:applyAllianceInfo 相同的数据来源与补全逻辑
function newWorldNeuralTile:requestAllianceInfoById(allianceId)
    if self._requestedAllianceId == allianceId then
        return
    end
    self._requestedAllianceId = allianceId
    local GetAllianceListCommand = Drequire("game.command.GetAllianceListCommand")
    local callback = function(data)
        if not isTileAlive(self) then
            return
        end
        if not data or not data.list then
            return
        end
        for _, info in pairs(data.list) do
            if tostring(info.uid or "") == tostring(allianceId) then
                self:setAllianceDisplay(info.abbr, info.alliancename, info.icon, true)
                return
            end
        end
    end
    local cmd = GetAllianceListCommand.create("", allianceId, 1, 1, callback)
    cmd:send()
end

function newWorldNeuralTile:refreshAllianceDisplay()
    if not self.cityInfo then
        return
    end
    
     local allianceId = getCityInfoProperty(self.cityInfo, "allianceId")
     if allianceId == "" then
        self:setAllianceDisplay("", "", "", false)
        return
     end
        

    local abbr = getCityInfoProperty(self.cityInfo, "allianceAbbr")
    local name = getCityInfoProperty(self.cityInfo, "allianceName")
    local flagName = getCityInfoProperty(self.cityInfo, "pic")
   
    -- if abbr == "" then
    --     abbr = getCityInfoProperty(self.cityInfo, "m_aArea_simpleName")
    -- end
    -- if name == "" then
    --     name = getCityInfoProperty(self.cityInfo, "m_aArea_name")
    -- end
    -- if flagName == "" then
    --     flagName = getCityInfoProperty(self.cityInfo, "m_aArea_flag")
    -- end
    -- if allianceId == "" then
    --     allianceId = getCityInfoProperty(self.cityInfo, "m_aArea_id")
    -- end

    local hasAlliance = allianceId ~= ""
    self:setAllianceDisplay(abbr, name, flagName, hasAlliance)
    -- if allianceId ~= "" and (abbr == "" or name == "" or flagName == "") then
    --     self:requestAllianceInfoById(allianceId)
    -- end
end


--- 状态文案多语言 id（与 NewWorldNeuralController 表一致）
function newWorldNeuralTile:getOpStateDisplayLangId(opState)
    if tonumber(opState) == OpState.OccupiedContesting then
        return "53169906"
    end
    return NewWorldNeuralController.getOpStateDisplayLangId(opState)
end

--- 状态标签颜色：可争夺相关三色为 #fe421d，其余为 #f6e89a
function newWorldNeuralTile:getOpStateLabelColorC3b(opState)
    local s = tonumber(opState)
    if s == OpState.OpenUnclaimed or s == OpState.OccupiedContesting or s == OpState.OccupiedPostShield then
        return cc.c3b(0xfe, 0x42, 0x1d)
    end
    return cc.c3b(0xf6, 0xe8, 0x9a)
end

--- 状态文案 + 倒计时：OpenUnclaimed 仅状态；其余 endTime>0 时 m_lblCityState 拼接 CC_SECTOA，<=0 仅状态文案
function newWorldNeuralTile:refreshCityStateLabelText()
    local opState = self.m_opState
    if opState == nil then
        return
    end
    local langId = self:getOpStateDisplayLangId(opState)
    if not langId then
        return
    end
    local base = getLang(langId)
    if opState == OpState.OpenUnclaimed then
        self.ui.m_lblCityState:setString(base)
        return
    end
    local t = self:getLeftTime()
    if t > 0 then
        self.ui.m_lblCityState:setString(base .. " " .. CC_SECTOA(t))
    else
        self.ui.m_lblCityState:setString(base)
    end
end

function newWorldNeuralTile:getLeftTime()
    local et = tonumber(self.luaMap and self.luaMap[fk.et])
    if not et then
        return 0
    end
    return math.max(et - getTimeStamp(), 0)
end

function newWorldNeuralTile:addProtect(pos,index) --添加保护罩
    local   spr = CCLoadSprite:call("createSprite", "protect.png")
   -- spr:setScale(0.75)
    spr:setOpacity(155)
    spr:setPosition(cc.p(pos.x, pos.y + 50))
    local sequence = cc.Sequence:create(cc.DelayTime:create(1.2), cc.FadeTo:create(0.6, 255), cc.DelayTime:create(0.6), cc.FadeTo:create(1.2, 155))
    spr:runAction(cc.RepeatForever:create(sequence))
    spr:setLocalZOrder(index)
    return  spr
end 

--- 统一入口：先重置再按状态进对应空函数，便于接入
function newWorldNeuralTile:refreshUiByOpState(opState)
    self.m_opState = opState

    local c3b = self:getOpStateLabelColorC3b(opState)
    if c3b then
        self.ui.m_lblCityState:setColor(c3b)
    end

    self:refreshAllianceDisplay()
	self.ui.m_pNodeProject:removeAllChildren()
    self:refreshOccupyHead()
	self:closeSchedule()

	if opState ~= OpState.OpenUnclaimed then
		self.endTime = self:getLeftTime()
	else
		self.endTime = 0
	end
      
    self:refreshCityStateLabelText()

    if opState ~= OpState.OpenUnclaimed and self.endTime > 0 then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
    end

	if opState == OpState.ClosedFirstContest or opState == OpState.ControlledShield then --保护罩
		local project = self:addProtect(ccp(0,0),9990)
        project:setScale(2)
        self.ui.m_pNodeProject:addChild(project)  
	end	
end

--- 恢复默认显隐 / 清计时与动效（具体节点由你实现）
function newWorldNeuralTile:resetUiState()
	self:closeSchedule() --先停止计时器
end



function newWorldNeuralTile:onEnter()
    self.m_isTileAlive = true
    -- endTime 与定时器由 refreshUiByOpState 维护；勿在此清零
    --[[
	self.endTime = 0
	 if not self.v_scheduleId and self.endTime > 0 then
           self.timeNode:setVisible(true)
           self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
           self:updateTime()
       end
    ]]
end

function newWorldNeuralTile:onExit()
    self.m_isTileAlive = false
    self.m_occupyHeadRequestUid = nil
	self:stopAllActions()
    self:closeSchedule()
end


function newWorldNeuralTile:updateTime(dt)
    --[[
    self.endTime = self.endTime - 1

    if self.endTime > 0 then
        self.m_timeLabel:setString(CC_SECTOA(self.endTime))
    else
        self.timeNode:setVisible(false)
        self:closeSchedule()
    end
    ]]
    if self.m_opState == OpState.OpenUnclaimed then
        self:closeSchedule()
        return
    end
    self.endTime = self:getLeftTime()
    self:refreshCityStateLabelText()
    if (tonumber(self.endTime) or 0) <= 0 then
        self:closeSchedule()
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(self.cityIndex))
    end
end

function newWorldNeuralTile:closeSchedule()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

function addnewWorldNeuralTile(index)
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.NEUTRAL_OP then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = newWorldNeuralTile:create(index, luaMap,cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret
end

return newWorldNeuralTile
