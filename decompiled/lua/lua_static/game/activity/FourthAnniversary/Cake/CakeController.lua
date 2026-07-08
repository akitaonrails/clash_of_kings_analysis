local CakeController = class("CakeController")

--------------------------- 蛋糕数据 ---------------------------
local CakeDataCmd = class("CakeDataCmd", LuaCommandBase)
function CakeDataCmd.create(callBack)
    local ret = CakeDataCmd.new()
    ret._callBack = callBack
    ret:initWithName("fouranniversarycake.data")
    return ret
end

function CakeDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    -- dump(tbl, "CakeDataCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    
    return true
end

function CakeController:reqCakeData()
	local function callBackFunc( tbl )
		-- dump(tbl,"reqCakeData callBackFunc+++",10)
        self:processCakeData(tbl)
	end
	local cmd = CakeDataCmd.create(callBackFunc)
	cmd:send()
end 

-- "reqCakeData callBackFunc+++" = {
--     "_cok_"           = "784858000030"
--     "addingTime"      = "1533785177"
--     "box_information" = {
--         1 = {
--             "has_got"   = "0"
--             "reward_id" = "240003"
--             "target_id" = "1"
--         }
--         2 = {
--             "has_got"   = "0"
--             "reward_id" = "240004"
--             "target_id" = "2"
--         }
--         3 = {
--             "has_got"   = "0"
--             "reward_id" = "240005"
--             "target_id" = "3"
--         }
--         4 = {
--             "has_got"   = "0"
--             "reward_id" = "240006"
--             "target_id" = "4"
--         }
--         5 = {
--             "has_got"   = "0"
--             "reward_id" = "240007"
--             "target_id" = "5"
--         }
--     }
--     "donate_item" = {
--         1 = {
--             "item_id"   = "213855"
--             "reward_id" = "240000"
--         }
--         2 = {
--             "item_id"   = "213856"
--             "reward_id" = "240001"
--         }
--         3 = {
--             "item_id"   = "213857"
--             "reward_id" = "240002"
--         }
--     }
--     "infoDic" = {
--     }
--     "process_num"     = "0"
--     "total_score"     = "10000"
-- }
-- 每一个元素包含target_id表示这是哪个宝箱，has_got  0表示未获得，1表示已领取，  2表示可领取，reward_id,对应的奖励reward
function CakeController:processCakeData(tbl)
    -- self.tblCakeBackData = tbl 
    self.hasDonated = (tbl.has_donate == "1") --是否捐献过奶油
    self.maxPro = tonumber(tbl.total_score)
    self.curPro = tonumber(tbl.process_num)
    self.redNaiYouId = 213855
    self.greenNaiYouId = 213856
    self.yellowNaiYouId = 213857
    if tbl.donate_item then 
        self.redNaiYouId = tbl.donate_item[1] and tbl.donate_item[1].item_id and tonumber(tbl.donate_item[1].item_id) 
        self.greenNaiYouId = tbl.donate_item[2] and tbl.donate_item[2].item_id and tonumber(tbl.donate_item[2].item_id) 
        self.yellowNaiYouId = tbl.donate_item[3] and tbl.donate_item[3].item_id and tonumber(tbl.donate_item[3].item_id)
    end
    local data = {}
    for k,v in pairs(tbl.box_information) do 
        data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=self.curPro, maxPro=self.maxPro}
    end
    -- dump(data,"data+++")
    
    local function sortfunc(a,b)
        return tonumber(a.target) < tonumber(b.target) 
    end

    if data and #(data) > 0 then 
        table.sort(data, sortfunc)
        local len  = #(data)
        for i=1,len do  --插入bottom数据
            data[i].cakeController = CakeController.getInstance()
            if i == 1 then 
                data[1].bottom = "0"
            else
                data[i].bottom = data[i-1].target
            end
        end
    end
    self.tblProData = data
    -- dump(self.tblProData,"self.tblProData+++")
    CCSafeNotificationCenter:postNotification("Msg.Cake.Data.Back")
end


--------------------------- 捐献奶油 ---------------------------
local DonateNaiYouCmd = class("DonateNaiYouCmd", LuaCommandBase)
function DonateNaiYouCmd.create(callBack,array)
    local ret = DonateNaiYouCmd.new()
    ret._callBack = callBack
    ret:putParam("donate_items", array)
    ret:initWithName("fouranniversarycake.donate")
    return ret
end

function DonateNaiYouCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    -- dump(tbl, "DonateNaiYouCmd:handleReceive+++",10)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

local GRAY="0"
local OPEN="1"
local PURPLE="2"
function CakeController:processNaiYouDonationBackData(tbl)
    -- self.tblNaiYouDonationBackData = tbl
    self.hasDonated = true
    self.curPro = tonumber(tbl.process_num)
    for k, v in pairs(self.tblProData) do 
        v.curPro = self.curPro
        if v.curPro >= tonumber(v.target) and v.state == GRAY then 
            v.state = PURPLE
        end
    end
    if tbl.reward then 
        local allRewards = {}
        for k,v in pairs(tbl.reward) do 
            for k1,v1 in pairs(v) do 
                allRewards[#allRewards + 1] = v1
            end
        end
        createTableFlyReward(allRewards)
    end
    -- dump(self.tblProData, "processNaiYouDonationBackData+++",10)
    CCSafeNotificationCenter:postNotification("Msg.NaiYou.Donation.Back")
end

function CakeController:donateNaiYou(tblData)
    local array = CCArray:create()
    for k,v in pairs(tblData) do 
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(v.itemId), "itemId")
        dict:setObject(CCInteger:create(v.itemNum), "itemNum")
        array:addObject(dict)
    end
    local function callBackFunc( tbl )
        -- dump(tbl,"donateNaiYou callBackFunc+++")
        self:processNaiYouDonationBackData(tbl)
    end
    local cmd = DonateNaiYouCmd.create(callBackFunc,array)
    cmd:send()
end 

----------------------------获取奖励-----------------------------
local GetDonateRewardCmd = class("GetDonateRewardCmd", LuaCommandBase)
function GetDonateRewardCmd.create(callBack,rwdIndex)
    local ret = GetDonateRewardCmd.new()
    ret._callBack = callBack
    ret:putParam("targetId", CCString:create(rwdIndex))
    ret:initWithName("fouranniversarycake.reward")
    return ret
end

function GetDonateRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function CakeController:processDonationRewardBackData(tbl)
    -- self.tblDonationRewardBackData = tbl
    if tbl.reward then 
        local allRewards = {}
        for k,v in pairs(tbl.reward) do 
            for k1,v1 in pairs(v) do 
                allRewards[#allRewards + 1] = v1
            end
        end
        createTableFlyReward(allRewards)
    end
end

function CakeController:getDonateReward(rewardIndex)
    local function callBackFunc( tbl )
        self:processDonationRewardBackData(tbl)
    end
    local cmd = GetDonateRewardCmd.create(callBackFunc,rewardIndex)
    cmd:send()
end 






---------------------------------------------------------
function CakeController.getInstance()
    if not _cake_controller_instance_ then 
        _cake_controller_instance_ = CakeController.new()
    end
    return _cake_controller_instance_
end

-- k1 = 上限 --蛋糕完成需要的奶油
-- k2 = 道具ID;积分
-- k3 = 道具ID;rewardID（捐献时用）
-- k4 = 礼包ID;积分
-- k5 = 礼包ID;rewardID
function CakeController:initConfigData(dict)
    if not dict then 
        return 
    end
    local params = dict:objectForKey("xxx")
    if params then
        
    end
end

function CakeController:isFunOpen()
    if self.bFunOpen == nil then
         self.bFunOpen = CCCommonUtilsForLua:isFunOpenByKey("4year_cake")
    end
    -- dump(self.bFunOpen,"cake bFunOpen+++")
    return self.bFunOpen
end

function CakeController:isActivityOpen()
    -- dump("CakeController:isActivityOpen+++")
    if self:isFunOpen() then 
        local obj = ActivityController:call("getInstance"):call("getActObj", "57291")
        if obj then
            local startTime = tonumber(obj:getProperty("startTime"))
            local endTime = tonumber(obj:getProperty("endTime"))
            local now = getTimeStamp()
            if now >= startTime and now < endTime then
                return true
            end
        end
    end
    return false
end

function CakeController:getActiveStartAndEndTime()
    -- 活动id: 57291
    local startTime = 0
    local endTime = 0
    if self:isFunOpen() then
        local act = ActivityController:call("getActObj", "57291")
        if act then
            startTime = tonumber(act:getProperty("startTime"))
            endTime = tonumber(act:getProperty("endTime"))
        end
    end
    return startTime, endTime
end

function CakeController:getCakeProViewData()
    return self.tblProData 
end


return CakeController

