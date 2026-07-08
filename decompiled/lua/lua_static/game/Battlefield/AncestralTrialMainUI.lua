--[[
    先祖战场主UI
    2018.7.17   Awen
]]

local AncestralTrialMainUI = class("AncestralTrialMainUI", cc.Layer)

ccb["AncestralTrialMainUI"] = AncestralTrialMainUI or {}
--------------------------------------------------------------------------
local AncestralState = {
    None = 0,           -- 空
    Ready = 1,          -- 开始前准备
    PeaceStart = 2,     -- 护盾开始
    PeaceEnd = 3,       -- 护盾结束
    Battle = 4,         -- 战斗
}

function AncestralTrialMainUI.create()
    CCLoadSprite:call('loadDynamicResourceByName', 'Battlefield_face')
    local view = AncestralTrialMainUI.new()
    
    local winSize = cc.Director:getInstance():getIFWinSize()
	Drequire("game.Battlefield.AncestralTrialMainUI_ui"):create(view, 0, winSize)

	view:initView()
	return view
end

function AncestralTrialMainUI:initView()
    Dprint('AncestralTrialMainUI:initView')
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)    
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)

    self.v_battleState = AncestralState.None
    self.v_buring = false
    self.v_hasShowAlarm = false

    -- self:addWorldMapAreaNum()

    -- 适配iPhoneX
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_nodeBottom:setPositionY(75)
    end

    local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_skill")
    self.m_spaceData = {}
    self.m_effect2base = {}
   
    local roman = 0
    for k, v in ipairs4ScatteredT(xmlData) do
        roman = roman + 1
        local tmp = {
            ["targetScore"] = atoi(v.Bonus_points),
            ["icon"] = v.icon,
            ["id"] = v.id,
            ["roman"] = roman,
            ['effect'] = v.para1,
            ["num"] = v.para2,
        }
        table.insert(self.m_spaceData, tmp)
    end

    self.ui.m_nodeList:setVisible(false)

    for i = 0, 8 do
        self.ui["onClickBtnMiniMap"..i] = function ()
            self:onClickBtnMiniMap(i)
        end
    end
    self.ui.m_nodeWatch:setVisible(false)
    -- tip
    self.ui.m_nodeTip:setVisible(false)
    self.ui.m_labelTip:setString(getLang('3200068'))   --3200068=做好准备，战斗即将开始

    -- 世界提示
    self.ui.m_nodeWorldHint:setVisible(false)
    -- boss提示
    self.bossTipQueue = {}
    self.bossTipShow = false
    self.ui.m_nodeBuff:setVisible(false)

    -- 飞积分
    local _sprScore = CCLoadSprite:createSprite("ICON_zhanchang_1.png")
    self.v_nodeBatch = CCSpriteBatchNode:createWithTexture(_sprScore:getTexture())
    self.ui.m_nodeCollect:addChild(self.v_nodeBatch)

    self.v_showStartAnim = true
    self.v_scheduleTime = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
    self:refresh()
    self:refreshGeneralProperty(true)
    self:refreshBuffList()
    BattlefieldController.getInstance():reqReward()

    self.chatInitDirty = false

    registerTouchHandler(self)
    self:setSwallowsTouches(true)

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    playerInfo:setProperty("shouldChangePos", true)
end

function AncestralTrialMainUI:addWorldMapAreaNum()
    self.ui.m_pLabelBMFont109:setString("1")
    self.ui.m_pLabelBMFont110:setString("4")
    self.ui.m_pLabelBMFont111:setString("7")
    self.ui.m_pLabelBMFont112:setString("2")
    self.ui.m_pLabelBMFont113:setString("5")
    self.ui.m_pLabelBMFont114:setString("8")
    self.ui.m_pLabelBMFont115:setString("3")
    self.ui.m_pLabelBMFont116:setString("6")
    self.ui.m_pLabelBMFont117:setString("9")
    
    local _world = WorldMapView:call("instance")
    if _world then
        local safeNode = _world:call("getNeutralSafeNode")
        if safeNode then
            for area = 1, 9 do
                -- local bmFont = cc.LabelBMFont:create(tostring(area), "Arial_Bold.fnt")
                local bmFont = cc.Label:createWithSystemFont(tostring(area), "Arial", 256, cc.size(0, 0))
                local _centerStr = BattlefieldController.getInstance():getMapFieldCenterPoint(area - 1)
                if _centerStr then
                    local _centerList = string.split(_centerStr, ';' )
                    if #_centerList == 2 then
                        bmFont:setScale(6)
                        bmFont:setAnchorPoint(cc.p(0.5, 0.5))
                        bmFont:setOpacity(168)
                        bmFont:setColor(cc.c3b(168, 168, 168))
                        -- bmFont:setRotation(-45)
                        local _pointX = atoi(_centerList[1]) - 1
                        local _pointY = atoi(_centerList[2]) - 1
                        local mapPos = WorldController:call('getViewPointByTilePoint', ccp(_pointX, _pointY))
                        bmFont:setPosition(mapPos)
                        safeNode:addChild(bmFont)
                    end
                end
            end
        end
    end
end

function AncestralTrialMainUI:initChatList()
    CCLoadSprite:call("loadDynamicResourceByName", "BattlefieldRoom_face")

    local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_words")
    local rule = BattlefieldController.getInstance().chatRule
    local msgList = BattlefieldController.getInstance().msgList
    local playerMap = BattlefieldController.getInstance().v_ancestralUsersHashMap

    local msgMap = {}
    for msgId, msg in ipairs4ScatteredT(xmlData) do
        if msg.battle == "1" then
            msgMap[msgId] = msg
        end
    end

    self.simpleChatLayer = Drequire("game.CommonPopup.SimpleChatLayer").new(msgMap, msgList, playerMap, rule)
    self.ui.m_simpleChatNode:addChild(self.simpleChatLayer)
end

function AncestralTrialMainUI:refresh( data )
    -- 是否后端更新
    self.v_serverRefresh = (data ~= nil)
    Dprint("AncestralTrialMainUI:refresh v_serverRefresh", self.v_serverRefresh)

    self.v_score = BattlefieldController.getInstance().v_ancestralSelfScore
    -- self.ui.m_labelScore:setString(self.v_score)
    self:refreshSpace(false)
    self.ui.m_labelLive:setString(BattlefieldController.getInstance().v_ancestralCurPerson)
    self.ui.m_labelTotal:setString('/'..BattlefieldController.getInstance().v_ancestralTotalPerson)
    self.ui.m_labelKill:setString(BattlefieldController.getInstance().v_ancestralSelfKill)
    
    -- 初始化地图燃烧区域
    self.v_fireAreas = {}
    for i = 0, 8 do
        self.ui['m_burn'..i]:setVisible(false)
    end
    local _world = WorldMapView:call("instance")
    local _rangeNode = nil
    if _world then
        _rangeNode = _world:call("getFireGroundNode")
        if _rangeNode then
            Dprint('AncestralTrialMainUI:initView _rangeNode:removeAllChildren')
            _rangeNode:removeAllChildren()
            self.rangeSpSet = {}
        end
    end
    for i,v in ipairs(BattlefieldController.getInstance().v_ancestralFireArea) do
        self.ui['m_burn'.. v.area]:setVisible(true)
        self:getFireGroundSpr(v.area)
    end

    self:updateTime()
    -- self:updateScoreList()
    self:updatePosInMinMap()
    self:updateBurningState()
    self:updateTeamHp()
    -- self:updateBtnBuff()
end

-- 更新倒计时
function AncestralTrialMainUI:updateTime()
    local _nowStamp = GlobalData:call("getTimeStamp")
    local _endTime = 0
    if _nowStamp < BattlefieldController.getInstance().v_ancestralBattleStartTime then
        _endTime = BattlefieldController.getInstance().v_ancestralBattleStartTime
        if self.v_battleState ~= AncestralState.Ready then
            self.v_battleState = AncestralState.Ready
            self.ui.m_nodeTip:setVisible(true)
            self.ui.m_nodeTime:setPositionY(-255)
            --显示提示
            if cc.UserDefault:getInstance():getBoolForKey("isAncestralShowTipNew", true) then
                local view = Drequire('game.Battlefield.AncestralTrialTipView').create()
                PopupViewController:addPopupView(view)
            end
        end
    elseif _nowStamp < BattlefieldController.getInstance().v_ancestralBattleEndTime then
        if self.ui.m_nodeTime:getPositionY() == -255 then
            local _move = cc.MoveTo:create(0.3, cc.p(self.ui.m_nodeTime:getPositionX(), -70))
            local _seq = cc.Sequence:create(_move)
            self.ui.m_nodeTime:stopAllActions()
            self.ui.m_nodeTime:runAction(_seq)
        end

        self.ui.m_nodeTip:setVisible(false)
        if _nowStamp < BattlefieldController.getInstance().v_ancestralPeaceEndTime then
            self.v_battleState = AncestralState.PeaceStart
            self:showHint(BattlefieldController.getInstance().v_ancestralPeaceEndTime - _nowStamp)
            if self.v_showStartAnim then
                self.v_showStartAnim = false
                local view = Drequire('game.Battlefield.AncestralTrialStartView').create()
                self:addChild(view, 100000)
            end
        elseif _nowStamp == BattlefieldController.getInstance().v_ancestralPeaceEndTime then
            self.v_battleState = AncestralState.PeaceEnd
            self:showHint()
        else
            self.v_battleState = AncestralState.Battle
            --血量为0 & 无法复活切为ob状态
            -- if atoi(BattlefieldController.getInstance().v_ancestralSelfHp) == 0 and
            --     _nowStamp > BattlefieldController.getInstance().v_ancestralDeadTime then
            --     BattlefieldController.getInstance().v_ancestralState = 8
            -- end
            -- 处于观战模式时显示提示
		    if (not self.ui.m_nodeTip:isVisible()) and BattlefieldController.getInstance().v_ancestralState == 8 then	--8:BattleState.OB
                self.ui.m_nodeTip:setVisible(true)
                self.ui.m_labelTip:setString(getLang('3200100'))   --3200100=当前处于观战模式
                self.ui.m_blackScreen:setVisible(true)
            else
                self.ui.m_blackScreen:setVisible(false)
            end
        end
        _endTime = BattlefieldController.getInstance().v_ancestralBattleEndTime
    end
    
    _endTime = _endTime - _nowStamp
    -- Dprint("AncestralTrialMainUI:updateTime",_nowStamp,_endTime, BattlefieldController.getInstance().v_ancestralBattleStartTime,BattlefieldController.getInstance().v_ancestralPeaceEndTime)
    if _endTime >= 0 then
        self.ui.m_labelTime:setString(string.format("%02d:%02d", _endTime/60, _endTime%60))
    
        for i,v in ipairs(BattlefieldController.getInstance().v_ancestralFireArea) do
            self:getFireGroundSpr(v.area)
        end
    end
    self:updateBurningWarn()
    self:updateCastleUI()
    self:updateTeamState()
    self:updateExtra(_nowStamp)
    self:updateSoilderNode()
    self:refreshGeneralProperty()
    --更新buff倒计时
    -- self:updateBuffTime()
    -- BattlefieldController.getInstance():updateBossData4tip()
end

function AncestralTrialMainUI:updateBurningState()
    local pointId = WorldController:call("getSelfCityIndex")
    self.v_buring = BattlefieldController.getInstance():isPointBurning(pointId)
end

function AncestralTrialMainUI:updateBurningWarn()
    --提示玩家跑毒
    local nodeTipVis = self.ui.m_nodeTip:isVisible()
    if not nodeTipVis and self.v_buring then
        self.ui.m_nodeTip:setVisible(true)
        self.ui.m_labelTip:setString(getLang("52098396"))   --52098396=领主您正在毒圈之中，会持续掉血，请尽快迁城到安全地带
    end

    if BattlefieldController.getInstance().v_ancestralState == 8 then
        CCSafeNotificationCenter:postNotification("screenAlarm_hide")
        return
    end

    if self.v_buring == true and self.v_hasShowAlarm == false then
        Drequire("game.UIComponent.ScreenAlarmView"):create({["fadeTime"] = "1", ["fadeType"] = "red"})
        self.v_hasShowAlarm = true
    elseif self.v_buring == false then
        if self.v_hasShowAlarm then
            CCSafeNotificationCenter:postNotification("screenAlarm_hide")
            self.v_hasShowAlarm = false
        end
    end
end

local s_first_interval = 30
local s_other_interval = 90
local s_area_count = 9

function AncestralTrialMainUI:initBurnTimrArr(startTime)
    self.burnTimeArr = {}

    local timeStamp = startTime + s_first_interval
    for index = 1, s_area_count do
        timeStamp = timeStamp + s_other_interval
        table.insert(self.burnTimeArr, timeStamp)
    end
end

function AncestralTrialMainUI:caculateBurnTime(now)
    local startTime = BattlefieldController.getInstance().v_ancestralRealBattleStartTime
    if startTime == 0 then return 0 end

    if not self.burnTimeArr then
        self:initBurnTimrArr(startTime)
    end

    for _, timeStamp in ipairs(self.burnTimeArr) do
        if now < timeStamp then
            return timeStamp
        end
    end

    return self.burnTimeArr[s_area_count]
end

function AncestralTrialMainUI:caculateMonsterTime(now)
    local k1 = BattlefieldController.getInstance().v_ancestralMonsterRefreshK1
    local k2 = BattlefieldController.getInstance().v_ancestralMonsterRefreshK2
    local k3 = BattlefieldController.getInstance().v_ancestralMonsterRefreshK3
    local k4 = BattlefieldController.getInstance().v_ancestralMonsterRefreshK4

    if now < k1 then
        return k1
    elseif k1 <= now and now < k2 then
        return k2
    elseif k2 <= now and now < k3 then
        return k3
    else
        return k4
    end
end

function AncestralTrialMainUI:updateExtra(now)
    local burnTime = self:caculateBurnTime(now)
    local monsterTime = self:caculateMonsterTime(now)

    local monsterCnt = BattlefieldController.getInstance().v_ancestralMonsterCnt
    self.ui.m_extraText:setString(getLang("52098388", monsterCnt))                      --52098388=剩余礼盒：{0}

    if now <= burnTime then
        self.ui.m_cdBurn:setString(format_time(burnTime - now))
    else
        self.ui.m_cdBurn:setString("--:--")
    end
    
    if now <= monsterTime then
        self.ui.m_cdMonster:setString(format_time(monsterTime - now))
    else
        self.ui.m_cdMonster:setString("--:--")
    end
end

-- 更新增益按钮
function AncestralTrialMainUI:updateBtnBuff(  )
    if CCCommonUtilsForLua:isFunOpenByKey("war_elite_boss_refresh") then
        CCLoadSprite:call("loadDynamicResourceByName", "goods")
        CCLoadSprite:call("loadDynamicResourceByName", "artillery_face")        
        
        self.ui.m_nodeBuff:setVisible(true)
        local _showData = BattlefieldController.getInstance():getUIShowData4Boss()
        local _hasSelf = false
        if #_showData > 0 then
            local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local _playerUid = _playerInfo:getProperty("uid")
            _hasSelf = (_showData[1].uid == _playerUid)
        end
        
        local _icon = nil
        if _hasSelf then
            self.v_buffData = _showData[1]
            local _nowStamp = GlobalData:call("getTimeStamp")
            local _remain = atoi(self.v_buffData.endTime) - _nowStamp
            self.ui.m_labelBuffTime:setColor(_remain > 10 and cc.c3b(208, 124, 68) or cc.c3b(255, 35, 35))
            self.ui.m_labelBuffTime:setString(format_time(_remain))
            self.ui.m_nodeBuffTime:setVisible(true)
            

            local _iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", "war_trial_boss", self.v_buffData.id, "castle_icon")
            _icon = CCLoadSprite:createSprite(_iconPath .. ".png")
            CCCommonUtilsForLua:setSpriteGray(_icon, false)
        else
            self.ui.m_nodeBuffTime:setVisible(false)
            _icon = CCLoadSprite:createSprite("tile_pop_icon20.png")
            CCCommonUtilsForLua:setSpriteGray(_icon, true)
        end
        
        self.ui.m_nodeBuffIcon:removeAllChildren()
        if _icon then
            CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 100, false)
            self.ui.m_nodeBuffIcon:addChild(_icon)
        end
    end
end

-- 更新buff倒计时
function AncestralTrialMainUI:updateBuffTime(  )
    local _nowStamp = GlobalData:call("getTimeStamp")
    if self.ui.m_nodeBuffTime:isVisible() and self.v_buffData then
        local _remain = atoi(self.v_buffData.endTime) - _nowStamp
        if _remain >= 0 then
            self.ui.m_labelBuffTime:setColor(_remain > 10 and cc.c3b(208, 124, 68) or cc.c3b(255, 35, 35))
            self.ui.m_labelBuffTime:setString(format_time(_remain))
        else
            self.v_buffData = nil
            self.ui.m_nodeBuffTime:setVisible(false)
            local _icon = CCLoadSprite:createSprite("tile_pop_icon20.png")
            self.ui.m_nodeBuffIcon:removeAllChildren()
            if _icon then
                CCCommonUtilsForLua:setSpriteGray(_icon, true)
                CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 100, false)
                self.ui.m_nodeBuffIcon:addChild(_icon)
            end
        end
    end

    for index, value in pairs(BattlefieldController.getInstance().v_ancestralBossData or {}) do
        if value.endTime and atoi(value.state) == 1 then
            local _point = nil
            local _uid = nil
            if atoi(value.endTime) >= _nowStamp then
                local _flag = tonumber(value.refreshFlag) or 0
                if _flag ~= 1 and _flag >= 0 then
                    value.refreshFlag = 1
                    _point = value.pointId
                    _uid = value.uid
                end
            else
                if value.refreshFlag ~= -1 then
                    value.refreshFlag = -1
                    _point = value.pointId
                    _uid = value.uid
                end
            end
            -- Dprint("AncestralTrialMainUI:updateBuffTime", _point, BattlefieldController.getInstance().v_ancestralSelfPoint)
            if _point and _uid then
                if _point == tostring(BattlefieldController.getInstance().v_ancestralSelfPoint) or _uid == BattlefieldController.getInstance().v_playerUid then
                    BattlefieldController.getInstance().v_ancestralRefreshCity = true
                else
                    for i,v in ipairs(BattlefieldController.getInstance().v_ancestralUsers) do
                        if _point == tostring(v.point) or _uid == v.uid then
                            v.ancestralRefreshCity = true
                            break
                        end
                    end
                end
            end
        end
    end
end

--------------------------------------------------
-- 更新积分
function AncestralTrialMainUI:updateScore(data)
    Dprint("AncestralTrialMainUI:updateScore",self.v_score,BattlefieldController.getInstance().v_ancestralSelfScore)
    self.v_serverRefresh = true
    if self.v_score < BattlefieldController.getInstance().v_ancestralSelfScore then
        local _index = tolua.cast(data,"CCInteger"):getValue()
        -- 飞积分动画
        if _index >= 0 then
            local _tilePt = WorldController:call('getPointByIndex', _index)
            local _viewPt = WorldController:call('getViewPointByTilePoint', _tilePt)
            local instance = WorldMapView:call("instance")
            if instance then
                local _view = instance:call("getHFViewport")
                if _view then
                    local _centerTilePt = _view:call('getCurrentCenterGridPoint')
                    local _offsetPt = cc.p(_viewPt.x - _centerTilePt.x, _centerTilePt.y - _viewPt.y)
                    local _realSize = cc.Director:getInstance():getIFWinSize()
                    local _startPt = nil
                    if CCCommonUtilsForLua:isIosAndroidPad() then
                        _startPt = cc.p((_offsetPt.x + _realSize.width / 2) / 2.4, (- _realSize.height / 2 - _offsetPt.y) / 2.4)
                    else
                        _startPt = cc.p(_offsetPt.x + _realSize.width / 2, - _realSize.height / 2 - _offsetPt.y)
                    end
                    local _endPt = cc.p(120, -40)
                    
                    local _num = 3
                    for i = 1, _num do
                        FlyCell:call("createForLua", _startPt, _endPt, WorldResourceType.AncestralScore, 'ICON_zhanchang_1.png', 5, self.v_nodeBatch, i*0.2, self.ui.m_proNodeSpace)
                    end
                end
            end
        end
        
        if self.v_scheduleScore then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleScore)
        end        

        self.v_scoreAdd = math.floor((BattlefieldController.getInstance().v_ancestralSelfScore - self.v_score) / 10)

        local function callback()
            self.v_scheduleScore = self:getScheduler():scheduleScriptFunc(function(dt) self:animScoreLabel() end, 0.1, false)
        end
        local _delay = cc.DelayTime:create(0.5)
        local _callback = cc.CallFunc:create(callback)
        local _seq = cc.Sequence:create(_delay, _callback)
        self:stopAllActions()
	    self:runAction(_seq)
    end
end

-- 积分值变化动画
function AncestralTrialMainUI:animScoreLabel()
    self.v_score = self.v_score + self.v_scoreAdd
    if self.v_score > BattlefieldController.getInstance().v_ancestralSelfScore then
        self.v_score = BattlefieldController.getInstance().v_ancestralSelfScore
        if self.v_scheduleScore then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleScore)
        end

		CCSafeNotificationCenter:postNotification("AncestralTrialScoreCell:refresh")
        -- self:updateScoreList()
        self:refreshSpace()
    end
    -- self.ui.m_labelScore:setString(self.v_score)
end

-- 更新时代积分
function AncestralTrialMainUI:refreshSpace(showAd)
    local score = BattlefieldController.getInstance().v_ancestralSelfScore

    local now = 0
    local max = 0
    local nowSpaceId = ""
    local index = 0
    for pos, data in ipairs(self.m_spaceData) do
        if score < data.targetScore then
            now = score
            max = data.targetScore
            index = pos
            nowSpaceId = data.id
            break
        end
    end

    if index == 0 then
        index = table.getn(self.m_spaceData)
    end

    local stringFormat = "Roman_%d.png"
    local path = self.m_spaceData[index].icon
    local sf = CCLoadSprite:call("loadResource", path .. ".png")
    if sf then
        self.ui.m_spaceSp1:setSpriteFrame(sf)
    end
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_spaceSp1, 38)

    local roman = self.m_spaceData[index].roman
    local path = string.format(stringFormat, roman)
    self.roman = roman

    local sf = CCLoadSprite:call("loadResource", path)
    if sf then
        self.ui.m_romanSp1:setSpriteFrame(sf)
    end

    if index == table.getn(self.m_spaceData) then
        self.ui.m_proNodeSpace:setVisible(false)
        self.ui.m_spaceSp2:setVisible(false)
        self.ui.m_romanSp2:setVisible(false)

        nowSpaceId = self.m_spaceData[index].id
    else
        self.ui.m_proNodeSpace:setVisible(true)
        self.ui.m_spaceSp2:setVisible(true)

        local percent = now / max
        if percent > 1 then percent = 1 end
        if percent < 0 then percent = 0 end
        self.ui.m_spaceScorePro:setScaleX(percent)

        local path = self.m_spaceData[index + 1].icon
        local sf = CCLoadSprite:call("loadResource", path .. ".png")
        if sf then
            self.ui.m_spaceSp2:setSpriteFrame(sf)
        end
        CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_spaceSp2, 38)

        local roman = self.m_spaceData[index + 1].roman
        local path = string.format(stringFormat, roman)

        local sf = CCLoadSprite:call("loadResource", path)
        if sf then
            self.ui.m_romanSp2:setSpriteFrame(sf)
        end
    end

    if self.v_spaceId and atoi(nowSpaceId) > atoi(self.v_spaceId) then
        if showAd ~= false then
            self:showSpaceAdvance(index)
        end
    end

    self.v_spaceId = nowSpaceId
end

-- 时代进阶
function AncestralTrialMainUI:showSpaceAdvance(index)
    local preMap = {}
    for i = 1, index - 2 do
        local preConfig = self.m_spaceData[i] 
        if preConfig then
            local preEffect = splitString(preConfig.effect or "", ";")
            local preNum = splitString(preConfig.num or "", ";")
            for index, value in ipairs(preEffect) do
                preMap[value] = atoi(preMap[value]) + atoi(preNum[index])
            end
        end
    end

    local nowMap = {}
    local nowConfig = self.m_spaceData[index - 1]
    if nowConfig then
        local nowEffect = splitString(nowConfig.effect, ";")
        local nowNum = splitString(nowConfig.num, ";")
        for index, value in ipairs(nowEffect) do
            nowMap[value] = nowNum[index]
        end
    end

    local adData = {}
    for key, value in pairs(nowMap) do
        local data = BattlefieldController.getInstance():getBuffDataByEffect(key)
        if data then
            local pre = self.m_effect2base[key] + atoi(preMap[key])
            local now = pre + atoi(nowMap[key])

            local cellData = {
                ["icon"] = data.icon,
                ["name"] = data.name,
                ["num"] = string.format("%s → %s", CC_ITOA_K(pre), CC_ITOA_K(now)),
            }
            table.insert(adData, cellData)
        end
    end

    local adView = Drequire("game.Battlefield.AncestralLevelUp").new(self.roman, adData)
    local uiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 1)
    if uiLayer then
        uiLayer:addChild(adView)
    end
end

-- 更新积分等位列表
function AncestralTrialMainUI:updateScoreList()
    self.v_scoreIndex = 0 
    for i,v in ipairs(self.v_tableSkill) do
        local _selfScore = tonumber(BattlefieldController.getInstance().v_ancestralSelfScore) or 0
        local _score = tonumber(v.Bonus_points) or 0
        if _selfScore >= _score then
            self.v_scoreIndex = self.v_scoreIndex + 1
        else
            break
        end
    end

    if self.v_serverRefresh then
        if self.v_scoreIndex ~= self.v_scoreInitIndex and self.v_scoreIndex ~= self.v_lastScoreIndex then
            local _path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/BattlefieldAnim/"
            self.ui.m_nodeParticleScore:removeAllChildren()
            for i = 0, 3 do
                local _particle = ParticleController:call("createParticleForLua", _path .. "battlepoint_"..i..'.plist')
                if _particle then
                    self.ui.m_nodeParticleScore:addChild(_particle)
                end
            end
        end
    else
        self.v_scoreInitIndex = self.v_scoreIndex
    end

    local _scrollIndex = self.v_scoreIndex
    if self.v_scoreIndex < 4 then
        if self.v_scoreIndex > 0 and self.v_serverRefresh then
            self:showReward()
        end
        return
    elseif self.v_scoreIndex > #self.v_tableSkill - 2 then
        _scrollIndex = #self.v_tableSkill - 2
    end

    if self.v_scheduleScoreList then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleScoreList)
    end

    self.v_scoreListTargetOffsetX = ( _scrollIndex - 3 ) * self.v_scoreCellWidth * -1
    local _scoreListCurOffsetX = self.v_scrollView:getContentOffset().x
    if self.v_scoreListTargetOffsetX ~= _scoreListCurOffsetX then
        self.v_scoreListStepIndex = 0
        self.v_scoreListSetpOffsetX = ( self.v_scoreListTargetOffsetX - _scoreListCurOffsetX ) / 10
        self.v_scheduleScoreList = self:getScheduler():scheduleScriptFunc(function(dt) self:updateScoreListOffset() end, 0.1, false)
    else
        self:showReward()
    end
end

-- 更新积分等位列表偏移
function AncestralTrialMainUI:updateScoreListOffset()
    local _scoreListCurOffsetX = self.v_scrollView:getContentOffset().x
    if self.v_scoreListStepIndex >= 10 then
        _scoreListCurOffsetX = self.v_scoreListTargetOffsetX
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleScoreList)
        self:showReward()
    else
        self.v_scoreListStepIndex = self.v_scoreListStepIndex + 1
        _scoreListCurOffsetX = _scoreListCurOffsetX + self.v_scoreListSetpOffsetX
    end
    -- Dprint("AncestralTrialMainUI:updateScoreListOffset",self.v_scoreListTargetOffsetX,self.v_scoreListSetpOffsetX,_scoreListCurOffsetX)
    self.v_scrollView:setContentOffset(CCPoint(_scoreListCurOffsetX, 0))
end

-- 积分等位激活后，展示获得到奖励
function AncestralTrialMainUI:showReward()
    if self.v_serverRefresh and self.v_scoreIndex ~= self.v_lastScoreIndex then
        self.v_lastScoreIndex = self.v_scoreIndex
        local _data = self.v_tableSkill[self.v_scoreIndex]
        -- dump(_data,"AncestralTrialMainUI:showReward")
        if _data then
            -- 图标
            local _frame = CCLoadSprite:call("getSF", _data.icon..'.png')
            if _frame then
                self.ui.m_scoreRewardIcon:setDisplayFrame(_frame)
            end
            -- 标题
            self.ui.m_scoreRewardTitle:setString(getLang('3200067', CC_CMDITOA(_data.Bonus_points)))  --3200067=累积{0}分奖励！
            -- 描述
            local _text = BattlefieldController.getInstance().getAncestralScoreDesc(_data)
            self.ui.m_scoreRewardDesc:setString(_text)
            
            self.v_animManager:runAnimationsForSequenceNamed("score_reward")

            -- 浮动再提示
            local function callback()
		        LuaController:flyHint("", "", _text)
            end
            local _delay = cc.DelayTime:create(6)
            local _callback = cc.CallFunc:create(callback)
            local _seq = cc.Sequence:create(_delay, _callback)
            self:runAction(_seq)
        end
    end
end
--------------------------------------------------

-- 更新小地图上指示位置
function AncestralTrialMainUI:updatePosInMinMap()
    --刷新高级迁城道具
    local _point = WorldController:call("getInstance"):getProperty("selfPoint")
    BattlefieldController.getInstance().v_ancestralSelfPoint = WorldController:call("getIndexByPoint", _point)
    -- dump(_point, 'AncestralTrialMainUI:updatePosInMinMap '..BattlefieldController.getInstance().v_ancestralMapSize)
    local _mapSize = BattlefieldController.getInstance().v_ancestralMapSize
    if _point and _mapSize > 0 then
        local _halfTileWidth = 100 / _mapSize
        local _halfTileHeight = 50 / _mapSize
        local _x = (_point.x - _point.y) * _halfTileWidth
        local _y = (_point.x + _point.y) * _halfTileHeight * -1
        -- Dprint('AncestralTrialMainUI:updatePosInMinMap', _mapSize, _halfTileWidth,_halfTileHeight, _x, _y)
        self.ui.m_curPos:setVisible(true)
        
        local _moveTo = cc.MoveTo:create(0.5, cc.p(_x, _y))
        self.ui.m_curPos:stopAllActions()
        self.ui.m_curPos:runAction(cc.Sequence:create(_moveTo, nil))
    else
        self.ui.m_curPos:setVisible(false)
    end
    
    self:updateMemberMiniMap()
    self:updateEnemyMiniMap()
end

function AncestralTrialMainUI:addMiniTag(iconPath, pointId, node)
    local _point = WorldController:call("getPointByIndex", atoi(pointId))
    local _mapSize = BattlefieldController.getInstance().v_ancestralMapSize

    local _halfTileWidth = 100 / _mapSize
    local _halfTileHeight = 50 / _mapSize
    local _x = (_point.x - _point.y) * _halfTileWidth
    local _y = (_point.x + _point.y) * _halfTileHeight * -1
    
    local icon = CCLoadSprite:call("createSprite", iconPath)
    icon:setPosition(_x, _y)
    icon:setAnchorPoint(ccp(0.5, 0))
    node:addChild(icon)
end

function AncestralTrialMainUI:updateMemberMiniMap()
    self.ui.m_memberMiniNode:removeAllChildren()

    local mineUid = PlayerInfoController:getUid()
    local members = BattlefieldController.getInstance().v_ancestralTeam
    for _, member in ipairs(members) do
        if atoi(member.hp) > 0 and member.uid ~= mineUid then
            self:addMiniTag("BG_zhanchang_map_1lan.png", member.point, self.ui.m_memberMiniNode)
        end
    end
end

function AncestralTrialMainUI:updateEnemyMiniMap()
    self.ui.m_enemyMiniNode:removeAllChildren()

    local alliUuid = PlayerInfoController:getAllianceId()
    local allPeople = BattlefieldController.getInstance().v_ancestralUsersHashMap
    
    local enemyShowDis = BattlefieldController.getInstance().v_ancestralEnemyDis
    
    local function isValid(pointId1, pointId2)
        local _point1 = WorldController:call("getPointByIndex", atoi(pointId1))
        local _point2 = WorldController:call("getPointByIndex", atoi(pointId2))
        local _x = math.abs(_point1.x - _point2.x)
        local _y = math.abs(_point1.y - _point2.y)
        local _max = _x > _y and _x or _y
        return _max <= enemyShowDis
    end

    local members = BattlefieldController.getInstance().v_ancestralTeam

    for _, user in pairs(allPeople) do
        if atoi(user.hp) > 0 and user.allianceId ~= alliUuid then
            local show = false
            for _, member in ipairs(members) do
                if isValid(user.point, member.point) then
                    show = true
                    break
                end
            end

            if show then
                self:addMiniTag("BG_zhanchang_map_1hong.png", user.point, self.ui.m_enemyMiniNode)
            end
        end
    end
end

-- 更新小地图燃烧区
function AncestralTrialMainUI:setFireArea()
    Dprint("AncestralTrialMainUI:setFireArea")
    local _showTime = BattlefieldController.getInstance().v_ancestralFireTime - GlobalData:call("getTimeStamp")
    self.ui.m_labelFireTime:setString(_showTime)
    self.ui.m_labelFireTime:setVisible(true)
    if self.v_scheduleFire then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleFire)
    end
    self.v_scheduleFire = self:getScheduler():scheduleScriptFunc(function(dt) self:updateFireAreaTime() end, 1, false)

    -- 小地图燃烧区域动画
    local _name = 'm_burn'..BattlefieldController.getInstance().v_ancestralFireIndex
    Dprint("AncestralTrialMainUI:setFireArea",_name)
    self.ui[_name]:stopAllActions()
    self.ui[_name]:setVisible(true)
    local fadeout = cc.FadeOut:create(0.5)
    local fadein = cc.FadeIn:create(0.5)
    local seq = cc.Sequence:create(fadeout, fadein, nil)
    self.ui[_name]:runAction(cc.RepeatForever:create(seq))

    -- 大地图燃烧区域动画
    local _fireSpr = self:getFireGroundSpr(BattlefieldController.getInstance().v_ancestralFireIndex)
    if _fireSpr then
        local fadeout2 = cc.FadeOut:create(0.5)
        local fadeTo = cc.FadeTo:create(0.5, 100)
        local seq = cc.Sequence:create(fadeout2, fadeTo, nil)
        _fireSpr:stopAllActions()
        _fireSpr:runAction(cc.RepeatForever:create(seq))
    end

    -- 提示
    local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
    _worldTime = _worldTime * 1000
    _worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)

    local _time = _worldTime + 1000 * 60
    --3200061={0}秒钟后，火焰地区会增加。请尽快传送到安全区域
    local _tip = getLang('3200061', _showTime)
    CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip, FlyHintType.FLY_HINT_NORMAL)

end

-- 更新小地图燃烧倒计时
function AncestralTrialMainUI:updateFireAreaTime()
    Dprint("AncestralTrialMainUI:updateFireAreaTime")
    local _time = BattlefieldController.getInstance().v_ancestralFireTime - GlobalData:call("getTimeStamp")
    if _time <= 0 then
        self.ui.m_labelFireTime:setVisible(false)
        if self.v_scheduleFire then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleFire)
        end
        
        -- 小地图燃烧区域动画
        local _name = 'm_burn'..BattlefieldController.getInstance().v_ancestralFireIndex
        Dprint("AncestralTrialMainUI:updateFireAreaTime",_name)
        local fadein = cc.FadeIn:create(0.1)
        local seq = cc.Sequence:create(fadein, nil)
        self.ui[_name]:stopAllActions()
        self.ui[_name]:runAction(seq)

        -- 大地图燃烧区域动画
        local _fireSpr = self:getFireGroundSpr(BattlefieldController.getInstance().v_ancestralFireIndex)
        if _fireSpr then
            local fadeTo = cc.FadeTo:create(0.5, 100)
            local seq = cc.Sequence:create(fadeTo, nil)
            _fireSpr:stopAllActions()
            _fireSpr:runAction(seq)
        end
    else
        self.ui.m_labelFireTime:setString(_time)
    end
end

-- 获取指定区域地面燃烧sprite
function AncestralTrialMainUI:getFireGroundSpr( areaIndex )
    local _name = 'fire'.. areaIndex 
    if self.v_fireAreas[_name] then
        return self.v_fireAreas[_name]
    end

    local _world = WorldMapView:call("instance")
    if _world then
        local _rangeNode = _world:call("getFireGroundNode")
        if _rangeNode then
            local _centerStr = BattlefieldController.getInstance():getMapFieldCenterPoint( areaIndex )
            if _centerStr then
                local _centerList = string.split( _centerStr, ';' )
                Dprint("AncestralTrialMainUI:getFireGroundSpr _centerStr",_centerStr)
                if #_centerList == 2 then
                    self.v_fireAreas[_name] = CCLoadSprite:createSprite("red_block_spiculate.png")
                    self.v_fireAreas[_name]:setScale(BattlefieldController.getInstance().v_ancestralMapFieldDiameter)
                    self.v_fireAreas[_name]:setAnchorPoint(cc.p(0.5, 0.5))
                    self.v_fireAreas[_name]:setOpacity(100)
                    local _pointX = atoi(_centerList[1]) - 1
                    local _pointY = atoi(_centerList[2]) - 1
                    self.v_fireAreas[_name]:setPosition(WorldController:call('getViewPointByTilePoint', cc.p(_pointX, _pointY)))
                    local _index = tonumber(areaIndex) or 0
                    self.v_fireAreas[_name]:setTag(10000 + _index)
                    _rangeNode:addChild(self.v_fireAreas[_name])
                    return self.v_fireAreas[_name]
                end
            end
        end            
    end
    return nil
end

-- 更新顶栏存活数
function AncestralTrialMainUI:updateLive()
    self.ui.m_labelLive:setString(BattlefieldController.getInstance().v_ancestralCurPerson)
    self.ui.m_labelTotal:setString('/'..BattlefieldController.getInstance().v_ancestralTotalPerson)
end

-- 更新顶栏击杀数
function AncestralTrialMainUI:updateKill()
    Dprint("AncestralTrialMainUI:updateKill", BattlefieldController.getInstance().v_ancestralSelfKill)
    self.ui.m_labelKill:setString(BattlefieldController.getInstance().v_ancestralSelfKill)
end

-- 播放击杀结果动画
function AncestralTrialMainUI:animKillInfo()
    Dprint("AncestralTrialMainUI:animKillInfo")
    local _data = BattlefieldController.getInstance().v_ancestralKillInfo
    if _data then
        local _iconSize = 70
        -- 胜利者头像
        local _picPath = ''
        if _data.attpic == '' then
            _picPath = "g044.png"
        else
            _picPath = _picPath .. ".png"
        end

        local _iconWin = CCLoadSprite:call("createSprite", _picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(_iconWin, _iconSize, true)
        self.ui.m_nodeWin:addChild(_iconWin)

        local _picVer = tonumber(_data.attpicver) or 0
        if (CCCommonUtilsForLua:call("isUseCustomPic", _picVer)) then
            self.m_headImgNode = HFHeadImgNode:call("create")

            local _uid = _data.attuid
            local _picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", _uid, _picVer)
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_nodeWin, _picUrl, 1.0, _iconSize, true)
        end

        -- 失败者头像
        _picPath = ''
        if _data.defpic == '' then
            _picPath = "g044.png"
        else
            _picPath = _picPath .. ".png"
        end

        local _iconLose = CCLoadSprite:call("createSprite", _picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(_iconLose, _iconSize, true)
        CCCommonUtilsForLua:call("setSpriteGray", _iconLose, true)
        self.ui.m_nodeLose:addChild(_iconLose)

        _picVer = tonumber(_data.defpicver) or 0
        if (CCCommonUtilsForLua:call("isUseCustomPic", _picVer)) then
            self.m_headImgNode = HFHeadImgNode:call("create")

            local _uid = _data.defuid
            local _picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", _uid, _picVer)
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_nodeLose, _picUrl, 1.0, _iconSize, true)
            local _head = self.ui.m_nodeLose:getChildByTag(10)
            if _head then
                CCCommonUtilsForLua:call("setSpriteGray", _head, true)
            end
        end

        -- 描述信息
        self.ui.m_killInfoDesc:setString(getLang('3200062', _data.attname, _data.defname))   --3200062=领主{0}迫使领主{1}投降了
        self.v_animManager:runAnimationsForSequenceNamed("kill_info")
    end
end

-- 显示跑马灯提示信息
function AncestralTrialMainUI:showHint( param, isForce, content )
    if self.v_hintState ~= self.v_battleState or isForce then
        self.v_hintState = self.v_battleState

		local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
		_worldTime = _worldTime * 1000
		_worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)

        local _time = _worldTime + 1000 * 60
        if self.v_hintState == AncestralState.Ready then
            local _tip = getLang('3200068')  --3200068=做好准备，战斗即将开始
            CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip, FlyHintType.FLY_HINT_NORMAL)
        elseif self.v_hintState == AncestralState.PeaceStart then
            local _tip = getLang('3200057')  --3200057=战斗已经开始。
            CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip, FlyHintType.FLY_HINT_NORMAL)
            local _tip2 = getLang('3200058', param)  --3200058=战争守护有效时间剩余{0}秒
            CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip2, FlyHintType.FLY_HINT_NORMAL)
        elseif self.v_hintState == AncestralState.PeaceEnd then
            local _tip = getLang('3200059')  --3200059=战争守护有效时间结束
            CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip, FlyHintType.FLY_HINT_NORMAL)
            local _tip2 = getLang('3200060')  --3200060=战争守护已消失
            CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, _tip2, FlyHintType.FLY_HINT_NORMAL)
        else
            CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, content, FlyHintType.FLY_HINT_NORMAL)
        end
    end
end

-- 显示世界奖励
function AncestralTrialMainUI:showWorldHint( dict )
    local _dict = tolua.cast(dict, "CCDictionary")
    local _data = dictToLuaTable(_dict)
    if _data then
        self.ui.m_labelWorldTitle:setString(_data.title)
        self.ui.m_labelWorldText:setString(_data.text)
        local _colorTable = {255, 255, 255}
        for i,v in ipairs(string.split(_data.color, ';') or {}) do
            _colorTable[i] = tonumber(v) or 0                
        end
        self.ui.m_labelWorldText:setColor(cc.c3b(_colorTable[1],_colorTable[2],_colorTable[3]))

        self.v_animManager:runAnimationsForSequenceNamed("world_hint")
    end
end

-- 显示boss通知
function AncestralTrialMainUI:showBossHint(dict)
    if dict then
        local data = dictToLuaTable(dict)
        table.insert(self.bossTipQueue, data)
    end

    if #self.bossTipQueue > 0 and self.bossTipShow == false then
        local tipData = table.remove(self.bossTipQueue, 1)
        self.ui.m_bossHintTitle:setString(tipData.title)
        self.ui.m_bossHintText:setString(tipData.text)
        self.ui.m_bossHintNode:setVisible(true)
        local function reset()
            self.bossTipShow = false
            self:showBossHint()
        end
        self.v_animManager:setAnimationCompletedCallback(reset)
        self.v_animManager:runAnimationsForSequenceNamed("boss_hint")
        self.bossTipShow = true
    end
end

-- 更新暸望塔
function AncestralTrialMainUI:updateWatch( data )
    local _isShow = tolua.cast(data,"CCInteger"):getValue()
    -- Dprint("AncestralTrialMainUI:updateWatch",_isShow)
    if _isShow > 0 then
        self.ui.m_nodeWatch:setVisible(true)
        if self.ui.m_nodeParticleWatch:getChildrenCount() == 0 then
            local _particle = ParticleController:call("createParticle", "Watchtower")
            if _particle then
                self.ui.m_nodeParticleWatch:addChild(_particle)
            end
        end
    else
        if self.ui.m_nodeWatch:isVisible() then
            self.ui.m_nodeWatch:setVisible(false)
            self.ui.m_nodeParticleWatch:removeAllChildren()
        end
    end
end

-- -------------------------------------------
-- 显示城堡着火
function AncestralTrialMainUI:playCityFire( data )
    self.v_fireCityIndex = tolua.cast(data,"CCInteger"):getValue()
    Dprint("AncestralTrialMainUI:playCityFire", self.v_fireCityIndex)
	WorldMapView:call("instance"):call("addBatchItem", BatchTagType.WarFire, self.v_fireCityIndex)
    if self.v_scheduleCityFire then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleCityFire)
	end
    self.v_scheduleCityFire = self:getScheduler():scheduleScriptFunc(function(dt) self:stopCityFire() end, 8, false)
end

function AncestralTrialMainUI:stopCityFire()
    if self.v_scheduleCityFire then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleCityFire)
    end
	WorldMapView:call("instance"):call("removeBatchParticle", self.v_fireCityIndex, BatchTagType.WarFire)
end

-- 显示城堡着火tip
function AncestralTrialMainUI:showCityFireTip()
    --3200066=城堡因为燃烧降低1点耐久度
    self:showHint(nil, true, getLang('3200066'))
end
-- -------------------------------------------
local function changeColor(now, max, label1, label2)
    if now < max then
        label1:setColor(cc.c3b(255, 255, 255))
        if label2 then
            label2:setColor(cc.c3b(255, 255, 255))
        end
    else
        label1:setColor(cc.c3b(255, 35, 35))
        if label2 then
            label2:setColor(cc.c3b(255, 35, 35))
        end
    end
end

local propValue = {}
local function changeAnim(propIndex, target, label, preText)
    local showText
    if preText then
        showText = string.join("", preText, CC_ITOA_K(target))
    else
        showText = CC_ITOA_K(target)
    end
    label:setString(showText)

    if propValue[propIndex] and propValue[propIndex] ~= target then
        local scaleTo1 = cc.ScaleTo:create(0.2, 1.5)
        local scaleTo2 = cc.ScaleTo:create(0.2, 1.0)
        local seq = cc.Sequence:create(scaleTo1, scaleTo2)
        local forever = cc.Repeat:create(seq, 2)
        local function reset() label:setScale(1) end
        local func = cc.CallFunc:create(reset)
        local seq2 = cc.Sequence:create(forever, func)
        label:stopAllActions()
        label:runAction(seq2)
    end
    propValue[propIndex] = target
end

local function getPositionX(label)
    return label:getPositionX() + label:getContentSize().width + 2
end

--更新领主属性信息
function AncestralTrialMainUI:refreshGeneralProperty(isInit)
    if isInit or self.v_battleState < AncestralState.PeaceStart then
        local var = "--/--"
        self.ui.m_propertyLabel1_1:setString(var)
        self.ui.m_propertyLabel2_1:setString(var)
        self.ui.m_propertyLabel3:setString(var)
        self.ui.m_propertyLabel4_1:setString(var)
        self.ui.m_propertyLabel5_1:setString(var)
        return
    end

    local effectMap = BattlefieldController.getInstance().v_ancestralEffect or {}
    --部队总数
    local total = ArmyController:call("getInstance"):call("getTotalArmyMan")
    local limit = BattlefieldController.getInstance().v_ancestralArmyLimit + atoi(effectMap["6311"])
    changeColor(total, limit, self.ui.m_propertyLabel1_1, self.ui.m_propertyLabel1_2)
    changeAnim("1_1", total, self.ui.m_propertyLabel1_1)
    changeAnim("1_2", limit, self.ui.m_propertyLabel1_2, "/")
    self.ui.m_propertyLabel1_2:setPositionX(getPositionX(self.ui.m_propertyLabel1_1))

    --没兵了城堡上面显示获取兵的按钮
    if total > 0 then
        BattlefieldController.getInstance():hideSoilderBtn()
    else
        BattlefieldController.getInstance():showSoilderBtn()
    end

    --行军总计
    local maxMarchNum = WorldController:call("getInstance"):call("getMaxMarchCount")
    local nowMarchNum = maxMarchNum - WorldController:call("getInstance"):call("getCurrentMarchCount");
    nowMarchNum = math.max(0, nowMarchNum)
    changeAnim("2_1", nowMarchNum, self.ui.m_propertyLabel2_1)
    changeAnim("2_2", maxMarchNum, self.ui.m_propertyLabel2_2, "/")
    self.ui.m_propertyLabel2_2:setPositionX(getPositionX(self.ui.m_propertyLabel2_1))

    --出征上限
    local num = TroopsController:call("getInstance"):call("getMaxSoilder", -1)
    changeAnim("3", num, self.ui.m_propertyLabel3)

    --大炮数量
    local allCount = require("game.artillery.ArtilleryManager").getAllCount()
    local limit = BattlefieldController.getInstance().v_ancestralBulletLimit + atoi(effectMap["6314"])
    changeColor(allCount, limit, self.ui.m_propertyLabel4_1, self.ui.m_propertyLabel4_2)
    changeAnim("4_1", allCount, self.ui.m_propertyLabel4_1)
    changeAnim("4_2", limit, self.ui.m_propertyLabel4_2, "/")
    self.ui.m_propertyLabel4_2:setPositionX(getPositionX(self.ui.m_propertyLabel4_1))

    --高级迁城
    local toolInfo = ToolController:call("getToolInfoByIdForLua", 200002)
    local toolNum = 0
    if toolInfo ~= nil then
        toolNum = toolInfo:call("getCNT")
    end
    local limit = BattlefieldController.getInstance().v_ancestralTpLimit + atoi(effectMap["6315"])
    changeColor(toolNum, limit, self.ui.m_propertyLabel5_1, self.ui.m_propertyLabel5_2)
    changeAnim("5_1", toolNum, self.ui.m_propertyLabel5_1)
    changeAnim("5_2", limit, self.ui.m_propertyLabel5_2, "/")
    self.ui.m_propertyLabel5_2:setPositionX(getPositionX(self.ui.m_propertyLabel5_1))

    self.m_effect2base["6311"] = BattlefieldController.getInstance().v_ancestralArmyLimit
    self.m_effect2base["6314"] = BattlefieldController.getInstance().v_ancestralBulletLimit
    self.m_effect2base["6315"] = BattlefieldController.getInstance().v_ancestralTpLimit
end

--更新队伍列表
function AncestralTrialMainUI:updateTeamList()
    if not self.chatInitDirty then
        self:initChatList()
        self:addWorldMapAreaNum()
        self.chatInitDirty = true
    end

    local teamData = BattlefieldController.getInstance().v_ancestralTeam
    self.ui:setTableViewDataSource("m_teamListView", teamData)
    self.ui.m_teamListView:setTouchEnabled(false)
end

--城堡ui刷新
function AncestralTrialMainUI:updateCastleUI()
    local castleUIset = BattlefieldController.getInstance().v_ancestralCoord2UI
    for _, ui in pairs(castleUIset) do
        ui:onEnterFrame()
    end
end

function AncestralTrialMainUI:updateTeamState()
    --队友状态更新
    local teamData = BattlefieldController.getInstance().v_ancestralTeam
    for index, player in ipairs(teamData) do
        local cell = self.ui.m_teamListView:cellAtIndex(index - 1)
        if cell then
            cell:onEnterFrame()
            --dieing
            if cell.state == 3 then
                self:setReviveRange(player, true)
            else
                self:setReviveRange(player, false)
            end
        end
    end
end

function AncestralTrialMainUI:setReviveRange(player, show)
    local rangeSp = self.rangeSpSet[player.uid]
    if rangeSp then 
        if show == false then
            rangeSp:removeFromParent()
            self.rangeSpSet[player.uid] = nil
        end 

        return
    end

    if show == false then return end

    local scale = BattlefieldController.getInstance().v_ancestralReviveDis * 2 + 1
    local _world = WorldMapView:call("instance")
    if _world then
        local _rangeNode = _world:call("getFireGroundNode")
        if _rangeNode then
            local rangeSp = CCLoadSprite:createSprite("blue_block_spiculate.png")
            rangeSp:setScale(scale)
            rangeSp:setAnchorPoint(ccp(0.5, 0.5))
            rangeSp:setOpacity(100)
            local point = WorldController:call("getPointByIndex", atoi(player.point))
            point.x = point.x - 1
            point.y = point.y - 1
            local mapPos = WorldController:call("getViewPointByTilePoint", point)
            mapPos.y = mapPos.y - _tile_height / 2
            rangeSp:setPosition(mapPos)
            rangeSp:setTag(atoi(player.point))
            _rangeNode:addChild(rangeSp)

            self.rangeSpSet[player.uid] = rangeSp
        end
    end
end

function AncestralTrialMainUI:updateTeamHp()
    --队友状态更新
    local teamData = BattlefieldController.getInstance().v_ancestralTeam
    for index, ally in ipairs(teamData) do
        local cell = self.ui.m_teamListView:cellAtIndex(index - 1)
        if cell then
            cell:refreshHp(ally.hp)
        end
    end
end

function AncestralTrialMainUI:onEnter( )
	Dprint('AncestralTrialMainUI:onEnter')
	registerScriptObserver(self, self.refresh, 'AncestralTrialMainUI:refresh')
	registerScriptObserver(self, self.updateScore, 'AncestralTrialMainUI:updateScore')
    registerScriptObserver(self, self.updatePosInMinMap, 'AncestralTrialMainUI:updatePosInMinMap')
    registerScriptObserver(self, self.updateBurningState, 'AncestralTrialMainUI:updateBurning')
	registerScriptObserver(self, self.setFireArea, 'AncestralTrialMainUI:setFireArea')
    registerScriptObserver(self, self.updateLive, 'AncestralTrialMainUI:updateLive')
    registerScriptObserver(self, self.updateKill, 'AncestralTrialMainUI:updateKill')
    registerScriptObserver(self, self.updateWatch, 'AncestralTrialMainUI:updateWatch')
    registerScriptObserver(self, self.showCityFireTip, 'AncestralTrialMainUI:showCityFireTip')
    registerScriptObserver(self, self.animKillInfo, 'AncestralTrialMainUI:animKillInfo')
    registerScriptObserver(self, self.playCityFire, 'AncestralTrialMainUI:playCityFire')
    registerScriptObserver(self, self.updateTeamHp, 'AncestralTrialMainUI:updateTeamHp')
    registerScriptObserver(self, self.refreshGeneralProperty, 'armyNumChange')
    registerScriptObserver(self, self.showWorldHint, 'AncestralTrialMainUI:showWorldHint')
    registerScriptObserver(self, self.showBossHint, 'AncestralTrialMainUI:showBossHint')
    registerScriptObserver(self, self.updateBtnBuff, 'AncestralTrialMainUI:updateBtnBuff')
    registerScriptObserver(self, self.updateTeamList, "AncestralTrialMainUI:updateTeam")
    registerScriptObserver(self, self.refreshBuffList, "AncestralTrialMainUI:refreshBuffList")
    registerScriptObserver(self, self.showRewardTip, "AncestralTrialMainUI:showRewardTip")

    self.v_animManager = ccb["AncestralTrialMainUI"]["mAnimationManager"]
end

function AncestralTrialMainUI:onExit(  )
	Dprint('AncestralTrialMainUI:onExit')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:refresh')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updateScore')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updatePosInMinMap')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updateBurning')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:setFireArea')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updateLive')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updateKill')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updateWatch')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:showCityFireTip')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:animKillInfo')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:playCityFire')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updateTeamHp')
    unregisterScriptObserver(self, 'armyNumChange')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:showWorldHint')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:showBossHint')
    unregisterScriptObserver(self, 'AncestralTrialMainUI:updateBtnBuff')
    unregisterScriptObserver(self, "AncestralTrialMainUI:updateTeam")
    unregisterScriptObserver(self, "AncestralTrialMainUI:refreshBuffList")
    unregisterScriptObserver(self, "AncestralTrialMainUI:showRewardTip")

    if self.v_scheduleTime then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleTime)
	end    
    if self.v_scheduleScore then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleScore)
    end 
    if self.v_scheduleScoreList then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleScoreList)
    end
    if self.v_scheduleFire then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleFire)
    end
    if self.v_scheduleCityFire then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleCityFire)
    end
end

function AncestralTrialMainUI:lazyInitBuffScroll()
    local effectMap = BattlefieldController.getInstance().v_ancestralEffect
    if not effectMap then return end

    local count = sizen(effectMap)
    local showCount = count
    local touchEnable = false
    if count > 6 then 
        showCount = 6.5 
        touchEnable = true
    end

    local showHeight = 40 * showCount
    local viewSize = cc.size(320, showHeight)
    self.ui.m_buffListBg:setContentSize(viewSize)
    self.ui.m_buffListBg:removeAllChildren()

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(false)
    scrollView:setDirection(1)
    scrollView:setBounceable(false)
    scrollView:setTouchEnabled(touchEnable)
    scrollView:setAnchorPoint(ccp(0, 0))
    scrollView:setSwallowsTouches(true)
    self.ui.m_buffListBg:addChild(scrollView)

    local contentNode = cc.Node:create()
    local height = 0
    
    for k, v in pairs(effectMap) do
        local data = BattlefieldController.getInstance():getBuffDataByEffect(k)
        if data then
            data.para = v
            local cell = Drequire("game.Battlefield.AncestralBuffCell").new(data)
            contentNode:addChild(cell)
            cell:setPositionY(height)
            height = height + 40
        end
    end

    scrollView:addChild(contentNode)
    scrollView:setContentSize(cc.size(viewSize.width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function AncestralTrialMainUI:refreshBuffList()
    if not CCLoadSprite:call("loadDynamicResourceByName", "science") then return end
    
    self.ui.m_buffListNode:removeAllChildren()

    local effectMap = BattlefieldController.getInstance().v_ancestralEffect
    if not effectMap then return end
    local count = sizen(effectMap)
    local margin = 0
    local cnt = 0
    for k, v in pairs(effectMap) do
        local node = self:getBuffNode(k)
        if node then
            node:setPositionX(margin)
            self.ui.m_buffListNode:addChild(node)

            margin = margin + 40
            cnt = cnt + 1
            if cnt == 5 then break end
        end
    end
end

function AncestralTrialMainUI:getBuffNode(effect)
    local data = BattlefieldController.getInstance():getBuffDataByEffect(effect)

    local node
    if data then
        node = cc.Node:create()
        node:setContentSize(cc.size(40, 40))
        node:setAnchorPoint(ccp(0, 0))

        local bg = CCLoadSprite:call("createSprite", "black_frame.png")
        bg:setScale(0.8)
        bg:setPosition(20, 20)
        node:addChild(bg)

        local icon = CCLoadSprite:call("createSprite", data.icon .. ".png")
        node:addChild(icon)
        icon:setPosition(20, 20)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 32, true)
    end

    return node
end

function AncestralTrialMainUI:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_buffListNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end    

    if not isTouchInsideVis(self.ui.m_buffListBg, x, y) then
        self.ui.m_buffListView:setVisible(false)
        return false
    end
end

function AncestralTrialMainUI:onTouchEnded(x, y)
    local effectMap = BattlefieldController.getInstance().v_ancestralEffect
    if not effectMap then return end
    if sizen(effectMap) > 0 then
        self.ui.m_buffListView:setVisible(true)
        self:lazyInitBuffScroll()
    end
end

-- 点击退出
function AncestralTrialMainUI:onClickBtnQuit()
    Dprint('AncestralTrialMainUI:onClickBtnQuit')
    local dialog = Drequire('game.Battlefield.AncestralTrialAskDialog')
    local view = dialog.create(T_QUIT)
    PopupViewController:addPopupView(view)
end

-- 点击帮助
function AncestralTrialMainUI:onClickBtnHelp()
    Dprint('AncestralTrialMainUI:onClickBtnHelp')
    -- local AncestralTrialHelpView = Drequire('game.Battlefield.AncestralTrialHelpView')
    -- local view = AncestralTrialHelpView.create(Battlefield.Ancestral, POS_ANCESTRAL_HELP)
    -- PopupViewController:addPopupView(view)
    
    local view = Drequire('game.Battlefield.AncestralTrialTipView').create()
    PopupViewController:addPopupView(view)
end

-- 点击顶栏
function AncestralTrialMainUI:onClickBtnTop()
    Dprint("AncestralTrialMainUI:onClickBtnTop")
    local view = Drequire('game.Battlefield.AncestralTrialTopHelpView').create()
    PopupViewController:addPopupView(view)
end

-- 点击积分区
function AncestralTrialMainUI:onClickNodeList()
    local AncestralTrialHelpView = Drequire('game.Battlefield.AncestralTrialHelpView')
    local view = AncestralTrialHelpView.create(Battlefield.Ancestral, POS_ANCESTRAL_SCORE)
    PopupViewController:addPopupView(view)
end

-- 点击暸望塔
function AncestralTrialMainUI:onClickBtnWatch()
    Dprint("AncestralTrialMainUI:onClickBtnWatch")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("WatchtowerView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

-- 点击邮件
function AncestralTrialMainUI:onClickBtnMail()
    Dprint('AncestralTrialMainUI:onClickBtnMail')
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenMailMainListPopupView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

-- 点击小地图块
function AncestralTrialMainUI:onClickBtnMiniMap(index)
    Dprint("AncestralTrialMainUI:onClickBtnMiniMap",index)
    
    local _centerStr = BattlefieldController.getInstance():getMapFieldCenterPoint( index )
    if _centerStr then
        local _centerList = string.split( _centerStr, ';' )
        Dprint("AncestralTrialMainUI:onClickBtnMiniMap _centerStr",_centerStr)
        if #_centerList == 2 then
            local _pointX = atoi(_centerList[1])
            local _pointY = atoi(_centerList[2])
            local _pointZ = tonumber(GlobalDataCtr.getCurServerId())

            local _selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
            local _r = (BattlefieldController.getInstance().v_ancestralMapFieldDiameter - 1) / 2
            if ( _selfPoint.x >= _pointX - _r and _selfPoint.x <= _pointX + _r and _selfPoint.y >= _pointY - _r and _selfPoint.y <= _pointY + _r )  then
                _pointX = _selfPoint.x
                _pointY = _selfPoint.y
            end

            local _maxX = WorldController:call("getInstance"):call("getMapXByType",MapType.ANCESTRAL_MAP)
            local _maxY = WorldController:call("getInstance"):call("getMapYByType",MapType.ANCESTRAL_MAP)
        
            if _pointX >= _maxX or _pointY >= _maxY then
                return
            end

            local worldMapView = WorldMapView:call("instance")
            if worldMapView then
                WorldMapView:call("gotoTilePoint1", cc.p(_pointX, _pointY), _pointZ, false)
            end
        end
    end
end

--点击击杀boss信息
function AncestralTrialMainUI:onClickBtnBuff()
    Dprint("AncestralTrialMainUI:onClickBtnBuff")
    local view = Drequire("game.Battlefield.AncestralBossBuffView"):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function AncestralTrialMainUI:showRewardTip()
    local rType, data, showAni = BattlefieldController.getInstance():getRewardTipData()

    local function flyReward(iconWp)
        if showAni == false or rType == 5 then return end

        local icon = CCLoadSprite:call("createSprite", data.icon)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 58)

        local pos = self:convertToWorldSpace(iconWp)
        icon:setPosition(pos)
        self:addChild(icon)
        
        local dstNode
        
        if rType == 1 then
            dstNode = self.ui.m_propertySp1
        elseif rType == 2 then
            dstNode = self.ui.m_propertySp5
        elseif rType == 3 then
            dstNode = self.ui.m_buffListNode
        elseif rType == 4 then
            dstNode = self.ui.m_propertySp4
        end

        local wp = dstNode:convertToWorldSpace(cc.p(0, 0))
        local dst = self:convertToNodeSpace(wp)

        local moveTo = cc.MoveTo:create(1, dst)
        local scaleTo  = cc.ScaleTo:create(1, 0, 0)
        local spawn = cc.Spawn:create(moveTo, scaleTo)
        
        local function callback() 
            icon:removeFromParent() 

            local scaleTo1 = cc.ScaleTo:create(0.1, 1.1, 1.1)
            local scaleTo2 = cc.ScaleTo:create(0.1, 0.9, 0.9)
            local seq = cc.Sequence:create(scaleTo1, scaleTo2)
            local forever = cc.Repeat:create(seq, 2)
            local function reset() dstNode:setScale(1) end
            local func = cc.CallFunc:create(reset)
            local seq2 = cc.Sequence:create(forever, func)
            dstNode:stopAllActions()
            dstNode:runAction(seq2)
        end

        local func = cc.CallFunc:create(callback)
        icon:runAction(
            cc.Sequence:create(
                cc.EaseSineIn:create(spawn), func)
            )
    end 

    local rwdComp = self:getValidRewardTip()

    if rwdComp then
        rwdComp:show(rType, data, flyReward)
    else
        rwdComp = Drequire("game.Battlefield.AncestralRewardTip").new()
        rwdComp:show(rType, data, flyReward)
        self.ui.m_rewardTipNode:addChild(rwdComp)
        table.insert(self.validRewardComp, rwdComp)
    end
end

function AncestralTrialMainUI:getValidRewardTip()
    self.validRewardComp = self.validRewardComp or {}

    for _, comp in ipairs(self.validRewardComp) do
        if not comp.working then
            return comp
        end
    end
end

function AncestralTrialMainUI:updateSoilderNode()
    local now = getTimeStamp()

    if BattlefieldController.getInstance().v_ancestralState == 8 then
        self.ui.m_soilderNode:setVisible(false)
        return
    end

    local reinforceTime = BattlefieldController.getInstance().v_ancestralReinforceTime
    if now < reinforceTime then
        self.ui.m_soilderNode:setVisible(true)

        local remain = reinforceTime - now
        self.ui.m_soilderText:setString(getLang("52098356", format_time(remain)))
    elseif now >= reinforceTime and reinforceTime ~= 0 then
        BattlefieldController.getInstance():getFreeArmy()
        self.ui.m_soilderNode:setVisible(false)
    else
        self.ui.m_soilderNode:setVisible(false)
    end
end

return AncestralTrialMainUI