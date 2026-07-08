-- @Author: yanwei
-- @Date:   2019-11-25 12:06:28
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-15 10:31:59
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivilizationUnders = class('DarkCivilizationUnders', cc.Layer)

function DarkCivilizationUnders:create(cityInfo, index)
    --加载动态资源
    CCLoadSprite:call("loadDynamicResourceByName", "DarkCivilization_face")
    local node = DarkCivilizationUnders.new()
    Drequire("game.darkCivilization.DarkCivilizationUnders_ui"):create(node, 0)
    if node:initNode(cityInfo, index) then 
        return node 
    end
end

function DarkCivilizationUnders:initNode( cityInfo, index )
    -- body
    -- registerNodeEventHandler(self)
    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")

    --test yanwei
    --[[
    self.luaMap.grid = 3
    self.luaMap.buildingId = '41600000'
    self.luaMap.state = '2'
    self.luaMap.endTime = 1579141389000
    self.luaMap.refreshTime = 1579141389000
    self.luaMap.occupyEndTime = 1579141389000
    ]]
    dump(self.luaMap, 'luaMap--')

    self.cityIndex = index
    --0-关闭 1、2、3-三个阶段
    self.state = tonumber(self.luaMap.state) or 0
    self:initCity()
    self:initState()
    return true
end

function DarkCivilizationUnders:initCity(  )
    -- 初始化城堡
    --[[
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    --粒子
    local plistPath = rootPath .. "skinparticle/fire_dot_red.plist"
    local particle = ParticleController:call("createParticleForLua", plistPath)
    if particle then
        -- particle:setContentSize(686,686)
        self.ui.m_nodeCity:addChild(particle)
        particle:setPosition(ccp(0, -180))
        particle:setZOrder(1)
    end
    --动画
    local skin_file = rootPath .. "sk_DragonCastle9_2_face_out.atlas" 
    local skin_json = rootPath .. "skinparticle/DragonCastle9_2_face_out.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        self.faceoutAnimationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if self.faceoutAnimationObj then
            self.faceoutAnimationObj:setAnimation(0, "animation", true)
            self.faceoutAnimationObj:setPosition(ccp(0, -180))
            self.ui.m_nodeCity:addChild(self.faceoutAnimationObj)
        end
    end
    skin_file = rootPath .. "sk_DragonCastle9_2_face_out1.atlas" 
    skin_json = rootPath .. "skinparticle/DragonCastle9_2_face_out1.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        self.faceoutAnimationObj1 = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if self.faceoutAnimationObj1 then
            self.faceoutAnimationObj1:setAnimation(0, "animation", true)
            self.faceoutAnimationObj1:setPosition(ccp(0, -180))
            self.ui.m_nodeCity:addChild(self.faceoutAnimationObj1)
        end
    end
    ]]
    --从配置中取
    local skin = DarkCivilizationCtr.getInstance():getSkinByIndex(self.cityIndex)
    if skin then
        self.ui.m_nodeCity:removeAllChildren()
        self.ui.m_nodeCity:addChild(skin)
    end

    --保护罩动画
    self.ui.m_sprProtec:setOpacity(155)
    local seque = cc.Sequence:create(cc.DelayTime:create(1.2), cc.FadeTo:create(0.6, 255), cc.DelayTime:create(0.6),cc.FadeTo:create(1.2, 155));
    self.ui.m_sprProtec:runAction(cc.RepeatForever:create(seque));
    --name
    local nameStr = getLang(DarkCivilizationCtr.getInstance():getCityProByIndex('k4', self.cityIndex))
    self.ui.m_lblCityName:setString(nameStr)
    -- 修改层级
    local pos = self.cityInfo:call("GetPositionInMap")    
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        self.ui.m_nodeOther:retain()
        self.ui.m_nodeOther:removeFromParent()
        labelBatch:addChild(self.ui.m_nodeOther, self.cityIndex)
        local nodePosX,nodePosY = self.ui.m_nodeOther:getPosition()
        self.ui.m_nodeOther:setPosition(pos.x+nodePosX, pos.y+nodePosY)
        self.ui.m_nodeOther:release()
    end 
end

function DarkCivilizationUnders:initState( ... )
    -- 根据状态初始化 0-关闭 1、2、3-三个阶段

    --城防值信息需要点击点的时候刷新
    self.ui.m_stateNode:setVisible(false)
    --攻打阶段
    self.ui.m_nodeStage:setVisible(true)
    if self.state == 0 then
        self.ui.m_nodeStage:setVisible(false)
        --城防值等信息
        self.ui.m_nodeInfo:setVisible(false)
        --征战状态倒计时
        self.ui.m_nodeVie:setVisible(false)
        --保护罩
        self.ui.m_sprProtec:setVisible(true)

        --未开启状态时判断有没有占领联盟
        local leagueAsn = self.cityInfo:getProperty("leagueAsn") or ''
        if leagueAsn ~= '' then
            self.ui.m_nodeInfo:setVisible(true)
            local desc = getLang(9711738)..leagueAsn
            self.ui.m_lblDesc:setString(desc)
        end
    elseif self.state == 1 then
        self.ui.m_sprProtec:setVisible(false)
        self.ui.m_nodeVie:setVisible(false)
        self.ui.m_nodeInfo:setVisible(true)
        self.ui.m_progress1:setVisible(true)
        self.ui.m_progress2:setVisible(false)
    elseif self.state == 2 then
        self.ui.m_sprProtec:setVisible(false)
        self.ui.m_nodeVie:setVisible(false)
        self.ui.m_nodeInfo:setVisible(true)
        self.ui.m_progress1:setVisible(false)
        self.ui.m_progress2:setVisible(true)
    elseif self.state == 3 then
        self.ui.m_sprProtec:setVisible(false)
        self.ui.m_nodeInfo:setVisible(false)
        self.ui.m_nodeVie:setVisible(true)
        --占领联盟
        local leagueAsn = self.cityInfo:getProperty("leagueAsn") or ''
        if leagueAsn ~= '' then
            self.ui.m_nodeInfo:setVisible(true)
            local desc = getLang(9711738)..leagueAsn
            self.ui.m_lblDesc:setString(desc)
        end
        self.ui.m_lblVieDesc:setString(getLang(9711739))
    end
    local strStage = DarkCivilizationCtr.getInstance():getStageName(self.state)
    self.ui.m_lblStage:setString(strStage)

end

function DarkCivilizationUnders:updateCutDown( dt )
    local nowTime = getTimeStamp()
    local timeDesc = getLang(9711725) --关闭时间
    if self.state == 0 then
        timeDesc = getLang(9711724) --开启时间
    end
    --开始结束的倒计时
    local leftTime = atoi(self.luaMap.endTime)/1000-nowTime;
    if leftTime<0 then
        self.ui.m_openClose:setVisible(false)
    else 
        self.ui.m_openClose:setVisible(true)
        local _stamp = format_time(leftTime)
        self.ui.m_lblTime:setString(timeDesc.._stamp)
    end
    --守军恢复时间
    if self.state == 1 or self.state == 2 then
        leftTime = atoi(self.luaMap.refreshTime)/1000-nowTime
        if leftTime < 0 then
            self.ui.m_nodeDesc:setVisible(false)
        else
            self.ui.m_nodeDesc:setVisible(true)
            _stamp = format_time(leftTime)
            self.ui.m_lblDesc:setString(getLang(9711729).._stamp)
        end
    end
    --争夺状态倒计时
    if self.state == 3 then
        leftTime = atoi(self.luaMap.occupyEndTime)/1000-nowTime
        if leftTime<0 then
            self.ui.m_nodeVie:setVisible(false)
        else
            self.ui.m_nodeVie:setVisible(true)
            _stamp = format_time(leftTime)
            self.ui.m_lblVie:setString(_stamp)
        end
    end
end

function DarkCivilizationUnders:onUpdateProgress( dict )
    local data = dictToLuaTable(dict)
    local point = atoi(data.point)
    if atoi(self.cityIndex) ~= point then
        --过滤点
        return
    end
    -- Dprint('self.cityIndex--'..self.cityIndex..'---'..point)
    -- 收到刷新信息
    if self.state ~= 1 and self.state ~= 2 then
        return
    end
    self.ui.m_stateNode:setVisible(true)
    local desc = getLang(9711728)
    local num = data.soldierCount
    local max = data.soldierMax
    local spr = self.ui.m_progress1
    if self.state == 2 then
        spr = self.ui.m_progress2
        desc = getLang(9711737)
        num = data.defence
        max = data.defenceMax
    end
    desc = desc..num
    self.ui.m_lblLeft:setString(desc)
    local progress = num/max
    progress = math.min(math.max(0, progress), 1)
    local oriRect = spr:getSpriteFrame():getRect()
    local rote = spr:getSpriteFrame():isRotated()
    --设置进度
    spr:setTextureRect(cc.rect(oriRect.x, oriRect.y, oriRect.width*progress, oriRect.height),rote, cc.size(oriRect.width*progress, oriRect.height))
end

function DarkCivilizationUnders:onEnter( ... )
    registerScriptObserver(self, self.onUpdateProgress, MSG_DARKCIV_UPDATE_PROGRESS)
    self:updateCutDown()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
end

function DarkCivilizationUnders:onExit( ... )
    unregisterScriptObserver(self, MSG_DARKCIV_UPDATE_PROGRESS)
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function addDarkCivilizationUnders( index )
	-- body
    local isOpen = CCCommonUtilsForLua:isFunOpenByKey("dark_civilization")
    local isShow = CCCommonUtilsForLua:isFunOpenByKey("dark_civilization_show")
	if (not isOpen) and (not isShow) then
        return nil
    end

	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
	    return nil
	end
    if cityInfo:getProperty("luaType") ~= WorldCityType.dark_civilization then
        dump(cityInfo:getProperty("luaType"),"yanwei cityInfo:getProperty(luaType) is ")
        return nil
    end

    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = DarkCivilizationUnders:create(cityInfo, index)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    if under.ui.m_nodeOther then
        ret:addObject(under.ui.m_nodeOther)
    end
    world:call("getCityBatchNode"):addChild(under, index)    
     
    return ret
end

return DarkCivilizationUnders
