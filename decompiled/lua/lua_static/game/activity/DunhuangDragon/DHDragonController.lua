-- @Author: yanwei
-- @Date: 2022-09-02 11:37:25
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-02 11:37:25
-- 敦煌龙
local DHDragonController = class('DHDragonController')
local instance = nil

function DHDragonController:getInstance()
    if not instance then
        instance = DHDragonController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function DHDragonController:purge()
    instance = nil
end

function DHDragonController:ctor()
    self.m_activityId = '57690'
    self.m_isLoad = false
    self.m_dragonData = nil
end

function DHDragonController:init()
    
end

function DHDragonController:isLoadData()
    return self.m_isLoad
end

function DHDragonController:isOpen()
    local open = isFunOpenByKey('dh_dragon')
    local flag = ActivityController.getInstance():isActivityOpenWithTime( self.m_activityId )
    open = open and flag
    open = open and not isCrossServerNow()
    return open
end

function DHDragonController:openView(direct)
    if not self:isOpen() then
        return
    end
    local scene = cc.Director:sharedDirector():getRunningScene()
    local function showView()
        local view = Drequire('game.activity.DunhuangDragon.DHDragonView'):create()
        PopupViewController:addPopupInView(view)
    end
    local function callBack()
        CCCommonUtilsForLua.jumpToTarget(11,tonumber(self:getDragonData('pointId')))
        runTimeDelayFunc(scene, showView, 0.5)
    end
    self:reqBossData(callBack)
end

function DHDragonController:addBossLine(dict)
    -- 添加boss线
    if not self:isOpen() then
        return
    end
    local function showLine()
        local batchNode = nil 
        if dict:objectForKey("parentNode") then
            batchNode = dict:objectForKey("parentNode")
        end
        if batchNode then
            batchNode:removeChildByTag(25)
            local line = Drequire('game.activity.DunhuangDragon.DHDragonLine'):create()
            batchNode:addChild(line)
            line:setTag(25)
        end
    end
    showLine()
end

function DHDragonController:getDragonData(key)
    if not self.m_dragonData then
        return nil
    end
    return self.m_dragonData[key]
end

function DHDragonController:getIconConfig()
    return { iconName = "game.activity.DunhuangDragon.DHDragonIcon", iconType = 5, order = 2 }
 end

function DHDragonController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function DHDragonController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function DHDragonController:onSceneChangeFinish(sceneId)
    local isInWorld = sceneId == SCENE_ID_WORLD
    if not self:isOpen() and self._isCreateIcon then
        self:tryDestroyIcon()
        return
    end
    if not self:isOpen() then
        return
    end
    if isInWorld and not self._isCreateIcon then
        self:tryCreateIcon()
        self._isCreateIcon = true
    end
end

function DHDragonController:getDataConfig(key)
    --前端固定配置
    return CCCommonUtilsForLua:getPropByIdGroup("data_config", "DunhuangDragon", key)
end

function DHDragonController:addBossSpine(bossId,parent,isUI)
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local jsonName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", bossId, "monster_update")
    local atlasName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", bossId, "atlas")
    local skinconfig = CCCommonUtilsForLua:getPropByIdGroup('worldboss', bossId, 'skinconfig')
    local aniname = "dj"
    local isloop = true
    
    local ani = nil
    if not string.isNilOrEmpty(skinconfig) then
        ani = Drequire("game.avatar.AvatarFaceShowView").new(skinconfig)
        parent:addChild(ani)
    elseif not string.isNilOrEmpty(atlasName) then
        ani = Utils.createSpine( jsonName,aniname,atlasName)
        if ani then
            parent:addChild(ani)
        end
    end
    if not ani then
        --默认
        ani = IFSkeletonAnimation:call("create", "Spine/World/rm.json","World/World_3.atlas")
        if ani then 
            ani:setToSetupPose()
            ani:setAnimation(0, aniname, isloop) --初始状态都是待机
            parent:addChild(ani)
        end
    end
    if isUI then
        local scale = tonumber(self:getDataConfig('ui_scale')) or 1
        ani:setScale(tonumber(scale))
        local pos = self:getDataConfig('ui_pos')
        pos = string.split(pos, ',')
        if(#pos>=2) then
            ani:setPosition(cc.p(tonumber(pos[1]) or 0, tonumber(pos[2]) or 0))
        end
    end
    return ani
end

function DHDragonController:getScoreRewardData()
	local curPro = tonumber(self.m_dragonData.score)
    local score2box = string.splitNSep(self.m_dragonData.score2box, "|;" )--score|rewardId;score|rewardId
	local gotReward = string.split(self.m_dragonData.gotReward, ";")--领取的分数
    local gotMap = {}
    for i,v in ipairs(gotReward) do
        gotMap[v] = true
    end
	local data = {}
	for i, v in ipairs(score2box or {}) do
        local score = tonumber(v[1])
        local rewardId = v[2]
        local state = "0" --0,不可领，灰色；1,已领取；2,可领取，金色
		if curPro >= score then
			state = "2"
		end
        if gotMap[v[1]] then
            state = '1'
        end
		data[#data+1] = {reward=rewardId, state=state, target=score, rewardIndex=i, curPro=curPro}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				utils.requestServer('dh_dragon.reward',
					{{"score", CCInteger:create(data[i].target)}}, nil, function ( tbl )
							if tbl.rewardArr then
								local allRewards = {}
								for k, v in pairs(tbl.rewardArr) do
									allRewards[#allRewards + 1] = v
								end
								createTableFlyReward(allRewards)
							end
					end )
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	return data
end

--------------消息-----------------

function DHDragonController:reqBossData(callback)
    -- 请求数据
    local params = nil
    utils.requestServer('dh_dragon.data', params, nil, function ( tbl )
        self:parseBossData(tbl)
        self.m_isLoad = true
        gNotifierCenter:trigger(Events.DunhuangBossOnData, tbl)
        if callback then
            callback(tbl)
        end
	end )
end

function DHDragonController:parseBossData(tbl)
    self.m_dragonData = tbl
end

return DHDragonController