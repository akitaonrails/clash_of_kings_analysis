-- @Author: yanwei
-- @Date: 2022-08-05 11:50:57
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-05 11:50:57
-- 大地图宝箱领取界面
local TutorialBossTreasure = class('TutorialBossTreasure', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function TutorialBossTreasure:create(cityIndex)
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    local dataMap = cityInfo:call("getLuaMap") or {}
    local m_giftCfg = CCCommonUtilsForLua:getPropDictByIdGroup('field_gift', dataMap.configId)
    local control = nil
    if tonumber(m_giftCfg.bosstype) == 31 then
        control = FireEagleBossController:getInstance()
    end

    CCLoadSprite:call("loadDynamicResourceByName", "WorldGift_face")
    local view = TutorialBossTreasure.new()
    local ccb = "TutorialBossTreasure"

    if control then     
        CCLoadSprite:call("loadDynamicResourceByName", control.m_innerConfig.loadface)
        ccb = control.m_innerConfig.TreasureCCb
    end
    
    CCBLoadFile(ccb, view)
    if view:initView(cityIndex, control) then
        return view
    end
end

function TutorialBossTreasure:initView(cityIndex, control)
    if not self:init(true, 1) then
        return false
    end

    self.control = control
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self.m_cityIndex = cityIndex
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self.m_cityInfo = cityInfo
    local dataMap = cityInfo:call("getLuaMap") or {}
    local configId = dataMap.configId
    self.m_giftCfg = CCCommonUtilsForLua:getPropDictByIdGroup('field_gift', configId)
    self.m_detailData = nil

    self.m_listData = {}
    self.m_tableView = Utils.createTableView({parent = self.m_nodeReward, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})

    local actname = 'dj'
    local atlasname = self.m_giftCfg.atlasname
    local skinname = self.m_giftCfg.skinname
    local spine = Utils.createSpine(skinname, actname, atlasname)
    if spine then
        self.m_nodeSpine:addChild(spine)
    end

    self.m_lblTitle:setString(getLang(self.m_giftCfg.name))
    self.m_lblDesc:setString(getLang(self.m_giftCfg.des))
    self.m_lblReward:setString(getLang('52567030'))
    CCCommonUtilsForLua:setButtonTitle(self.m_gotoBtn, getLang('52567033'))
    return true
end

function TutorialBossTreasure:updateView()
    if self.control and self.control.m_innerConfig and self.control.m_innerConfig.dialogTreasure then 
        self.m_leftNum:setString(getLang(self.control.m_innerConfig.dialogTreasure["leftNum"], self.m_detailData.totalNum))--剩余个数
    else
        self.m_leftNum:setString(self.m_detailData.totalNum)--剩余个数
    end
    self.m_lblRewardNum:setString(getLang('52567032', self.m_detailData.userNum))--剩余领取次数

    self:initEndTime()

    self.m_rewardId = self.m_giftCfg.reward
    XEvtTimer:getRewardById(self.m_rewardId, function (rwdData, rewardId)
        -- body
        self:dealReward(rwdData, rewardId)
    end)
end

function TutorialBossTreasure:initEndTime()
    -- 倒计时
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.m_entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function TutorialBossTreasure:updateTime()
    -- 刷新时间
    local stateEndTime = tonumber(self.m_detailData.endTime) or 0
    local stateEndTime = stateEndTime/1000
    local now = getTimeStamp()
    local leftTime = stateEndTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        --持续时间
        self.m_lblTime:setString(getLang('52567027', CC_SECTOA(leftTime)))
    else
        -- refresh
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function TutorialBossTreasure:dealReward(rwdData, rewardId)
    -- body
    if not rwdData then
        return
    end
    if rewardId ~= self.m_rewardId then
        return
    end
    self.m_listData = {}
    for i,v in ipairs(rwdData) do
        table.insert(self.m_listData, v)
    end
    self.m_tableView:reloadData()
end

function TutorialBossTreasure:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function TutorialBossTreasure:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function TutorialBossTreasure:cellSizeForTable(tab, idx)
    return 90, 90
end

function TutorialBossTreasure:onTouchBegan(x, y)
    if not isTouchInsideVis(self.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function TutorialBossTreasure:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:onClickClose()
end

function TutorialBossTreasure:refreshDetail( dict )
	-- body
	if dict == nil then
        return
    end
    dict = tolua.cast(dict, "CCDictionary")
    local data = dictToLuaTable(dict)
    self.m_detailData = data
    self:updateView()
end

function TutorialBossTreasure:onClickClose()
    self:call("closeSelf")
end

function TutorialBossTreasure:onClickGoto()
    -- 领取
    if table.isNilOrEmpty(self.m_detailData) then
        return
    end
    --个人领取次数
    if tonumber(self.m_detailData.userNum) <= 0 then
        CCCommonUtilsForLua:call('flyText', getLang('650342', 0))
        return
    end
    --礼物总个数
    if tonumber(self.m_detailData.totalNum) <= 0 then
        CCCommonUtilsForLua:call('flyText', getLang('650341', 0)) --650341=大地图剩余礼物数量：{0}
        return
    end
    --行军队列
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, v in pairs(marchInfo) do
        if v:getProperty("ownerType") == PlayerType.PlayerSelf  and  v:getProperty("marchType") == MarchMethodType.WorldGift then
            CCCommonUtilsForLua:call('flyHint', '', '', getLang('670706')) --670706=同一时间只能有一个行军队列前往
            return
        end
    end
    self:reqMarch(self.m_cityInfo:getProperty("cityIndex"), MarchMethodType.WorldGift)
end

--出征领奖推送
function TutorialBossTreasure:reqMarch(index,marchType)
    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    utils.requestServer("world.march",{{"point",CCInteger:create(tostring(index))},{"type",CCInteger:create(marchType)},{"marchKey",CCString:create(md5Key)}},nil,function ( tbl )
    end)
    self:call('closeSelf')
end

function TutorialBossTreasure:onEnter()
    -- body
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    --点击详情   
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.m_cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function TutorialBossTreasure:onExit()
    -- body
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

function OpenWorldGiftTile(cityIndex)
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    if nil == cityInfo then
        return nil
    end
    local titleType = WorldCityType.WORLD_GIFT
    if cityInfo:getProperty("luaType") ~= titleType then 
        dump(cityInfo:getProperty("luaType"),"OpenWorldGiftTile is ")     
        return nil
    end
    local view = TutorialBossTreasure:create(cityIndex)
    PopupViewController:addPopupView(view)
end


return TutorialBossTreasure