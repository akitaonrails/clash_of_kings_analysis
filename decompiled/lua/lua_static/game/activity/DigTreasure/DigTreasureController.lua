local superClass = require("game.controller.KpiActMgr")
local DigTreasureController = class("DigTreasureController",superClass)
-- 协议文档 http://10.1.3.209:8181/docs/a/a-1f15h2s37bijs

--[[
    GigTreasureDataCmd: 主界面 协议
--]]
local GigTreasureDataCmd = class("GigTreasureDataCmd", LuaCommandBase)
function GigTreasureDataCmd:create()
    local ret = GigTreasureDataCmd.new()
    ret:initWithName("treasureDigging.data")
	return ret
end

function GigTreasureDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    dump(tbl, "GigTreasureDataCmd handleReceive")
    DigTreasureController.getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("TreasureDigging.Data")
    return true
end
--[[
    GigTreasureDataCmd: 挖宝 协议
--]]
local GigTreasureDigCmd = class("GigTreasureDigCmd", LuaCommandBase)
function GigTreasureDigCmd:create(type,index,multiple)
    local ret = GigTreasureDigCmd.new()
    ret:initWithName("treasureDigging.dig")
    ret:putParam("type", CCInteger:create(type))    
    ret:putParam("index", CCInteger:create(index))
    ret:putParam("multiple", CCInteger:create(multiple))
	return ret
end

function GigTreasureDigCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then 
        return tbl
     end
    dump(tbl, "GigTreasureDigCmd handleReceive")
    self.m_extrasGrid = {}
    self.m_extrasExtraGrid = {}
    DigTreasureController.getInstance():parseData(tbl)
    --CCSafeNotificationCenter:postNotification("TreasureDigging.Data")
    CCSafeNotificationCenter:postNotification("DIG_TREASURE_CALLBACK",CCInteger:create(atoi(tbl.bigRewardIndex)))
    return true
end

--[[
    GigTreasureDataCmd: 奖励预览 协议
--]]
local GigTreasureRewardCmd = class("GigTreasureRewardCmd", LuaCommandBase)
function GigTreasureRewardCmd:create()
    local ret = GigTreasureRewardCmd.new()
    ret:initWithName("treasureDigging.rewardPreview")
	return ret
end

function GigTreasureRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "GigTreasureRewardCmd handleReceive")
    DigTreasureController.getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("MSG_GET_REWARD_BACK")
    return true
end 

--[[********************************************************************************************
 ***                                        COK - 挖宝活动                                     ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            主控制器                                          *
 *                                            单例模式                                          *                                                                                         
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
 function DigTreasureController.getInstance()
    if not _DigTreasureInstance then
        _DigTreasureInstance = DigTreasureController.new()
    end
    return _DigTreasureInstance
end

function DigTreasureController:ctor()
    superClass.ctor(self,"57710","57709_face","treasure_digging")
    self.m_grid = {}             -- 格子数据
    self.m_bigRewardIndex = -1   -- 挖中大奖索引
    self.m_remainGridNum = 0     -- 本层剩余格子数量
    self.m_bigRewardItemId = ""  -- 大奖专属道具id
    self.m_costItemId = ""       -- 消耗道具ID
    self.m_costItemNum = 0       -- 一次消耗的道具数量
    self.m_freeNum = 0           -- 剩余免费次数
    self.m_bigReward = {}        -- 每层大奖奖励
    self.m_reward = {}           -- 每层奖励
    self.m_extrasGrid = {}       -- 额外挖开的格子数据
    self.m_treasureData  = {}    -- 挖奖数据
    self.m_canDigTreasure = true -- 是否可以挖
    self.m_digGrids = {}         -- 当前挖的格子索引
    self.m_goods = {}            -- 奖励
    self.m_bigRewardItemNumLowerLimit = 0 -- 中大奖下限
    self.m_bigRewardItemNumUpperLimit = 0 -- 中大奖上限
    self.m_digNum = 0            -- 本期挖奖的次数
    self.m_bigNum = 0            -- 本期大奖获得个数
    self.m_extrasExtraGrid = {}  --多挖一格的额外一格
    self.m_moreGridItemId = ""   -- 特殊道具ID
    self.m_isSkipAct = false     -- 是否跳过动画

    -- --测试数据
    -- self.m_costItemId = "212069" 
    -- self.m_costItemNum = 5 
end

--[[
    parseData: 数据解析
--]]
function DigTreasureController:parseData(data)
    --dump(data,"DigTreasureController---")
    if data.grid then 
        self.m_grid = data.grid 
    end
    
    if data.bigRewardIndex then
        self.m_bigRewardIndex = data.bigRewardIndex
    end

    if data.remainGridNum then
        self.m_remainGridNum = data.remainGridNum
    end

    if data.bigRewardItemId then
        self.m_bigRewardItemId = data.bigRewardItemId
    end

    if data.bigRewardItemNumLowerLimit then
        self.m_bigRewardItemNumLowerLimit = data.bigRewardItemNumLowerLimit
    end

    if data.bigRewardItemNumUpperLimit then
        self.m_bigRewardItemNumUpperLimit = data.bigRewardItemNumUpperLimit
    end

    if data.costItemId then
        self.m_costItemId = data.costItemId
    end

    if data.costItemNum then
        self.m_costItemNum = data.costItemNum
    end

    if data.freeNum then
        self.m_freeNum = data.freeNum
    end

    if data.bigReward then
        self.m_bigReward = data.bigReward
    end

    if data.reward then
        self.m_reward = data.reward
    end

    if data.extrasGrid then
        self.m_extrasGrid = data.extrasGrid
    end

    if data.extrasExtraGrid then
        self.m_extrasExtraGrid = data.extrasExtraGrid
    end

    if data.digGrids then
        self.m_digGrids = data.digGrids
    end

    if data.goods then
        self.m_goods = data.goods
    end
    
    if data.digNum then
        self.m_digNum = data.digNum
    end

    if data.bigNum then
        self.m_bigNum = data.bigNum
    end
    if data.moreGridItemId then
        self.m_moreGridItemId = data.moreGridItemId
    end
end

--[[
    reqData: 请求界面数据
--]]
function DigTreasureController:reqData()
    local cmd = GigTreasureDataCmd:create()
    cmd:send()
end

--[[ 
    reqData: 请求挖宝协议
    @type:
         0: 挖一格
         1: 挖一行
    @index: 格子索引
--]]
function DigTreasureController:treasureDiggingDig(type,index,multiple)
    local cmd = GigTreasureDigCmd:create(type,index,multiple)
    cmd:send()
end
--[[ 
    reqRewardData: 请求奖励预览 
--]]
function DigTreasureController:reqRewardData()
    local cmd = GigTreasureRewardCmd:create()
    cmd:send()
end
--[[ 
    showView: 展示界面
--]]
function DigTreasureController:showView( )
    if not self:isOpen() then
		return
	end
    if self:isResReady() then
        local view = Drequire("game.activity.DigTreasure.DigTreasureActView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end
--[[ 
    getRedDotCount: 计算小红点
--]]
function DigTreasureController:getRedDotCount(  )
    if not self:isOpen() then
        return 0
    end
    local count = 0
    if not table.isNilOrEmpty(self.daysData) then 
    end
    return count
end
--[[ 
    rewardAct: 奖励动画
--]]
function DigTreasureController:rewardAct()
    local array = CCArray:create()
    for k,v in pairs(self.m_goods) do 
        local arrdic = CCDictionary:create()
        local value = CCDictionary:create()
        value:setObject(CCString:create(v.itemId), "id")
        value:setObject(CCString:create(v.addNum), "num")
        arrdic:setObject(CCString:create("7"), "type")
        value = tolua.cast(value, "cc.Ref")
        arrdic:setObject(value, "value")
        arrdic = tolua.cast(arrdic, "cc.Ref")
        array:addObject(arrdic)
    end
	PortActController:call("flyReward", array, true)
	RewardController:call("retReward", array)
    self.m_goods = {}
    -- local scene = cc.Director:sharedDirector():getRunningScene()
    -- local time = self.m_bigRewardIndex ~= "-1" and 2.5 or 1.5
    -- runTimeDelayFunc(scene,function()            
    --     self.m_canDigTreasure = true 
    -- end, time)

end
--活动是否开启
-- function DigTreasureController:isOpen()
--     if isCrossServerNow() then return false end
--     if  not CCCommonUtilsForLua:isFunOpenByKey("new_server_seven_login_open") then return false end
--     local obj = ActivityController:call("getActObj", self.m_actId)
--     if obj then
--         local sT = tonumber(obj:getProperty("startTime"))
--         local eT = tonumber(obj:getProperty("endTime"))
--         self.startTime = sT
--         self.endTime = eT
--         local nowtime = getWorldTime()
--         if nowtime >= sT  and nowtime < eT then
--            return true
--         end
--     end
--     return false
-- end
return DigTreasureController
