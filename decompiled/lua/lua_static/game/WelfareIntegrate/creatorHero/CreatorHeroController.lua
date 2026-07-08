

----------------------------奖励-----------------------------
local CreatorHeroRewardMsg = "generalsfavorability.reward"
local GetCreatorRewardCmd = class("GetCreatorRewardCmd", LuaCommandBase)
function GetCreatorRewardCmd.create(callBack,rwdIndex)
    local ret = GetCreatorRewardCmd.new()
    ret._callBack = callBack
    ret:putParam("targetId", CCString:create(rwdIndex))
    ret:initWithName(CreatorHeroRewardMsg)
    return ret
end

function GetCreatorRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end


-----------------------------打开界面---------------------------------------
local CreatorHeroInfoMsg = "generalsfavorability.data"
local CreatorHeroInfoCmd = class("CreatorHeroInfoCmd", LuaCommandBase)
function CreatorHeroInfoCmd.create(Func)
    local ret = CreatorHeroInfoCmd.new()
    ret.callbackFun = Func
    ret:initWithName(CreatorHeroInfoMsg)
    return ret
end

function CreatorHeroInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callbackFun then 
    	self.callbackFun(tbl)
    end
    return true
end

-----------------------------分享---------------------------------------
local CreatorHeroShareMsg = "generalsfavorability.share"
local CreatorHeroShareCmd = class("CreatorHeroShareCmd", LuaCommandBase)
function CreatorHeroShareCmd.create(callbackFun)
    local ret = CreatorHeroShareCmd.new()
    ret.callbackFun = callbackFun
    ret:initWithName(CreatorHeroShareMsg)
    return ret
end

function CreatorHeroShareCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end


--------------------------------------------------------------------
local CreatorHeroSignMsg = "generalsfavorability.sign"
local CreatorHeroSignCmd = class("CreatorHeroSignCmd", LuaCommandBase)
function CreatorHeroSignCmd.create(callbackFun)
    local ret = CreatorHeroSignCmd.new()
    ret.callbackFun = callbackFun
    ret:initWithName(CreatorHeroSignMsg)
    return ret
end

function CreatorHeroSignCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end

-----------------------------确定不买礼包-------------------------
local CreatorHeroDisagreeBuyLibaoMsg = "generalsfavorability.donotbuy"
local CreatorHeroDisagreeBuyLibaoCmd = class("CreatorHeroDisagreeBuyLibaoCmd", LuaCommandBase)
function CreatorHeroDisagreeBuyLibaoCmd.create(Func)
    local ret = CreatorHeroDisagreeBuyLibaoCmd.new()
    ret.callbackFun = Func
    ret:initWithName(CreatorHeroDisagreeBuyLibaoMsg)
    return ret
end

function CreatorHeroDisagreeBuyLibaoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end

--------------------------------------------------------------
local CreatorHeroController = class("CreatorHeroController")
local _CreatorHeroController = _CreatorHeroController or nil

 -- 1 = {
 --     "id"      = "30701
 --     "level"   = "1"
 --     "reward"  = "25269
 --     "sum_num" = "50"
 -- }
 -- 2 = {
 --     "id"      = "30701
 --     "level"   = "2"
 --     "reward"  = "25269
 --     "sum_num" = "150"
 -- }
function CreatorHeroController:ctor()
    self.curLv = "1"
    self.curPoint = "0"
    self.nextPoint = "99999"
    self.hasShared = "0"
    self.hasSigned = "0"
    self.rewardNum = "0"
    self.signAddScore = "1"
    self.shareAddScore = "2"
    self.limitLordLv = 5
    self.speakIntevalTime = 10
    self.isActAllowToShow = true
    local xmlData = CCCommonUtilsForLua:getGroupByKey("creator_activity") 
    -- dump(xmlData, "CreatorHeroController xmlData+++")
    self.tblRewards = {}
    for k,v in pairs(xmlData) do 
        self.tblRewards[#self.tblRewards+1] = v
    end
    table.sort(self.tblRewards, function(a, b) return tonumber(a.level) < tonumber(b.level) end)
    -- dump(self.tblRewards, "CreatorHeroController self.tblRewards+++")
    self.maxLv = tonumber(self.tblRewards[#self.tblRewards].level)
end

function CreatorHeroController:initConfigData(dict)
    -- dump(dict,"CreatorHeroController:initConfigData+++")
    if not dict then 
        return 
    end
    local params = dict:objectForKey("creator_activity")
    -- dump(params,"error+++, fuck params.")
    if params then
        local tbl = dictToLuaTable(params)
        -- dump(tbl, "creator_activity initConfigData+++")
        self.signAddScore = tbl.k1
        self.shareAddScore = tbl.k2
        self.limitLordLv = tonumber(tbl.k3)
        self.speakIntevalTime = tonumber(tbl.k4)
    end
end

function CreatorHeroController:getCurReward()
    return self.tblRewards[tonumber(self.curLv)]
end

function CreatorHeroController:getAllReward()
    return self.tblRewards
end

function CreatorHeroController:isActivityOpen( )
    if CCCommonUtilsForLua:isFunOpenByKey("creator_activity") then 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if playerInfo then 
            local lv = playerInfo:getProperty("level")
            if lv >= self.limitLordLv and self.isActAllowToShow then 
                return true 
            end
        end 
    end
    return false
end

-- CreatorHero.Guided.Hero
-- CreatorHero.Guided.Main
function CreatorHeroController:setHasGuidedInView( viewName )
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")
    cc.UserDefault:getInstance():setBoolForKey(uid..".CreatorHero.Guided."..viewName, true)
end

function CreatorHeroController:isCanGuideInView( viewName )
    if self:isActivityOpen() then 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local uid = playerInfo:getProperty("uid")
        local hasGuided =  cc.UserDefault:getInstance():getBoolForKey(uid..".CreatorHero.Guided."..viewName, false)
        if not hasGuided then 
            return true
        end
    end
    return false
end

function CreatorHeroController:pushUpdateTipCountMsg( )
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateCreatorHero"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function CreatorHeroController:getInstance()
    if not _CreatorHeroController then 
        _CreatorHeroController = CreatorHeroController.new() 
    end
    return _CreatorHeroController
end

function CreatorHeroController:pullAllData()
    local function callBackFunc( tbl )
        self:processAllData(tbl)
        CCSafeNotificationCenter:postNotification(CreatorHeroInfoMsg)
    end
    local cmd = CreatorHeroInfoCmd.create(callBackFunc)
    cmd:send()
end

-- 时间戳choose_time,表示领取最后一个奖励的时间
function CreatorHeroController:processAllData(tbl)
    self.curLv = tbl.generals_favorability_level or "1"
    self.curPoint = tbl.generals_favorability_num or "0"
    self.nextPoint = tbl.generals_favorability_next_num ~= "-1" and tbl.generals_favorability_next_num or self.curPoint
    self.hasShared = tbl.has_shared ~= "0"
    self.hasSigned = tbl.has_signed ~= "0"
    self.rewardNum = tbl.reward_num or "0"
    self.isHeartFull = tonumber(self.curLv) >= self.maxLv
    self.isActAllowToShow = true --领完所有奖励后，第二天活动结束(即活动不再显示)
    local _chooseTime = (tonumber(tbl.choose_time) or 0) / 1000
    if _chooseTime > 0 then 
        if getTimeStamp() - _chooseTime > 86400 then --86400 = 24*60*60
            self.isActAllowToShow = false --活动该结束了
        end
    end
    if self.isActAllowToShow then 
        self:pushUpdateTipCountMsg()
    end
    -- dump(self, "all data in CreatorHeroController+++",10)
end

-- "reqReward callBackFunc+++" = {
--     "_cok_"                          = "7531640
--     "add_array" = {
--         1 = {
--             "type"  = "7"
--             "value" = {
--                 "count"      = "36"
--                 "itemId"     = "200350"
--                 "para1"      = "110"
--                 "para2"      = "100"
--                 "rewardAdd"  = "5"
--                 "uuid"       = "8c4807d48f64407
--                 "vanishTime" = "0"
--             }
--         }
--         2 = {
function CreatorHeroController:reqReward()
    local function callBackFunc( tbl )
        self:processRewardData(tbl)
        CCSafeNotificationCenter:postNotification(CreatorHeroRewardMsg)
    end
    local cmd = GetCreatorRewardCmd.create(callBackFunc)
    cmd:send()
end

function CreatorHeroController:processRewardData(tbl)
    self.hasGotEquip = false
    self.curLv = tbl.generals_favorability_level
    self.curPoint = tbl.generals_favorability_num
    self.nextPoint = tbl.generals_favorability_next_num ~= "-1" and tbl.generals_favorability_next_num or self.curPoint
    self.rewardNum = tbl.reward_num
    self:pushUpdateTipCountMsg()
    createTableFlyReward(tbl.add_array)
    for k,v in pairs(tbl.add_array) do 
        if v and v.value and v.value.itemId then 
            if self:isEquipment(v.value.itemId) then 
                self.hasGotEquip = true
                self.equipmentId = v.value.itemId
                break
            end
        end
    end
end

function CreatorHeroController:isEquipment( itemId )
   local name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", itemId, "name")
   if name and name ~= "" then 
        return true
   end
   return false
end

function CreatorHeroController:reqSign()
    local function callBackFunc( tbl )
        self.gotHeart = true
        self:processSignData(tbl)
        CCSafeNotificationCenter:postNotification(CreatorHeroSignMsg)
    end
    local cmd = CreatorHeroSignCmd.create(callBackFunc)
    cmd:send()
end

function CreatorHeroController:processSignData(tbl)
    self.curLv = tbl.generals_favorability_level
    self.curPoint = tbl.generals_favorability_num
    self.nextPoint = tbl.generals_favorability_next_num ~= "-1" and tbl.generals_favorability_next_num or self.curPoint
    self.hasShared = tbl.has_shared ~= "0"
    self.hasSigned = tbl.has_signed ~= "0"
    self.rewardNum = tbl.reward_num
    self:pushUpdateTipCountMsg()
end

function CreatorHeroController:reqShare()
    local function callBackFunc( tbl )
        self.gotHeart = true
        self:processShareData(tbl)
        CCSafeNotificationCenter:postNotification(CreatorHeroShareMsg)
    end
    local cmd = CreatorHeroShareCmd.create(callBackFunc)
    cmd:send()
end

function CreatorHeroController:processShareData(tbl)
    self.curLv = tbl.generals_favorability_level
    self.curPoint = tbl.generals_favorability_num
    self.nextPoint = tbl.generals_favorability_next_num ~= "-1" and tbl.generals_favorability_next_num or self.curPoint
    self.hasShared = tbl.has_shared ~= "0"
    self.hasSigned = tbl.has_signed ~= "0"
    self.rewardNum = tbl.reward_num
    self:pushUpdateTipCountMsg()
end



return CreatorHeroController


