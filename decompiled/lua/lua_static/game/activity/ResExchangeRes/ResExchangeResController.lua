local RechargeContinuousController = class("RechargeContinuousController")

-------------------------------------- 消息逻辑部分 ended --------------------------------------
-- local castleLevelUpRewardCmd = class("castleLevelUpRewardCmd", LuaCommandBase)
-- function castleLevelUpRewardCmd.create(level)
--     local ret = castleLevelUpRewardCmd.new()
--     ret:initWithName("castleLevelUp.reward")
--     ret:putParam("level", CCInteger:create(level))
--     -- dump(" castleLevelUpRewardCmd.create() ~~~~~~~~~~")
--     return ret
-- end

-- function castleLevelUpRewardCmd:handleReceive(dict)
--     -- dump(" castleLevelUpRewardCmd.handleReceive() ~~~~~~~~~~")
--     local tbl = self:parseMsg(dict)
--     if type(tbl) == "boolean" then
--         return tbl
--     end

--     return true
-- end

-- local castleCurLevelCmd = class("castleCurLevelCmd", LuaCommandBase)
-- function castleCurLevelCmd.create(callBack)
--     local ret = castleCurLevelCmd.new()
--     ret:initWithName("castleLevelUp.reward")
--     ret.callBack = callBack
--     -- ret:putParam("level", CCInteger:create(level))
--     -- dump(" castleCurLevelCmd.create() ~~~~~~~~~~")
--     return ret
-- end

-- function castleCurLevelCmd:handleReceive(dict)
--     -- dump(" castleCurLevelCmd.handleReceive() ~~~~~~~~~~")
--     local tbl = self:parseMsg(dict)
--     if type(tbl) == "boolean" then
--         return tbl
--     end

--     if ret.callBack then
--         ret.callBack(tbl)
--     end

--     return true
-- end
-------------------------------------- 消息逻辑部分 ended --------------------------------------

function RechargeContinuousController:ctor()
    self.m_xmlData = nil
    self.curLevel = nil
    self.getLevelNotifyKey = "getNewBeeCasterLevelNotify"
    self.getRewardNotifyKey = "getNewBeeCasterRewardNotify"
    self:getCurRewardLevel()
end

function RechargeContinuousController:fireCommonEvent(newKey, data)
end

function RechargeContinuousController:getFunOpen()
    if not UiCompoentControoller.checkHasInitData() then
        return CCCommonUtilsForLua:isFunOpenByKey("newbee_castle_reward")
    else
        if self.m_funOpenKey == nil then
            self.m_funOpenKey = CCCommonUtilsForLua:isFunOpenByKey("newbee_castle_reward")
        end
        return self.m_funOpenKey
    end
end

return RechargeContinuousController