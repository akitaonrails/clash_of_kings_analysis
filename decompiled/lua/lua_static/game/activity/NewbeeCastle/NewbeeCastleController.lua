local NewbeeCastleController = class("NewbeeCastleController")


-------------------------------------- 消息逻辑部分 ended --------------------------------------
local castleLevelUpRewardCmd = class("castleLevelUpRewardCmd", LuaCommandBase)
function castleLevelUpRewardCmd.create(level, callBack)
    local ret = castleLevelUpRewardCmd.new()
    ret:initWithName("castleLevelUp.reward")
    ret:putParam("level", CCInteger:create(level))
    ret.callBack = callBack
    -- dump(" castleLevelUpRewardCmd.create() ~~~~~~~~~~")
    return ret
end

function castleLevelUpRewardCmd:handleReceive(dict)
    -- dump(" castleLevelUpRewardCmd.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "castleLevelUpRewardCmd:handleReceive is:")
    if self.callBack then
        self.callBack(tbl)
    end

    return true
end

local castleCurLevelCmd = class("castleCurLevelCmd", LuaCommandBase)
function castleCurLevelCmd.create(callBack)
    local ret = castleCurLevelCmd.new()
    ret:initWithName("castleLevelUp.getLevel")
    ret.callBack = callBack
    -- ret:putParam("level", CCInteger:create(level))
    -- dump(" castleCurLevelCmd.create() ~~~~~~~~~~")
    return ret
end

function castleCurLevelCmd:handleReceive(dict)
    -- dump(" castleCurLevelCmd.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self.callBack then
        self.callBack(tbl)
    end

    return true
end
-------------------------------------- 消息逻辑部分 ended --------------------------------------

function NewbeeCastleController:ctor()
    self.m_xmlData = nil
    self.curLevel = nil
    self.getLevelNotifyKey = "getNewBeeCasterLevelNotify"
    self.getRewardNotifyKey = "getNewBeeCasterRewardNotify"
    self:getCurRewardLevel()
end

function NewbeeCastleController:getCurRewardLevel()
    if CCCommonUtilsForLua:isFunOpenByKey("castle_up_new") then --开关：castle_up_new，开时：自动发放奖励邮件，关时：手动领取
        -- 主城等级
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv == 30 then
            mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
        end
        self.curLevel =  mainCityLv + 1
        CCSafeNotificationCenter:call("postNotification", self.getLevelNotifyKey)
    else
        local function _callBack(data)
            -- dump(data, "CastleController:getCurRewardLe is: ")
            self.curLevel = (tonumber(data.castlelevel) or 1) + 1
            CCSafeNotificationCenter:call("postNotification", self.getLevelNotifyKey)
        end
        local cmd = castleCurLevelCmd.create(_callBack)
        cmd:send()
    end
end

function NewbeeCastleController:fireCommonEvent(newKey, data)
    if newKey == "openNewbeeCastleView" then
        local view = Drequire("game.activity.NewbeeCastle.NewbeeCastleView"):create()
        PopupViewController:addPopupInView(view)
        
    elseif newKey == "checkNewbeeCastleEnableState" then
        local result = self:checkEnableState()
        data:setObject(CCBool:create(result), "state")
        return
    elseif newKey == "openNewbeeCastlePopupView" then
        -- local view = Drequire("game.activity.NewbeeCastle.NewbeeCastlePopupView"):create(data)
        -- PopupViewController:addPopupView(view)
    elseif newKey == "checkNewbeeCastlePopupView" then
        local funOpen = self:getFunOpen()
        local beNewbeePop = false
        -- if funOpen then
        --     local curView = PopupViewController:call("getCurrentPopupView")
        --     if curView and curView.class.__cname == "NewbeeCastlePopupView" then
        --         beNewbeePop = true
        --     end
        -- end
        data:setObject(CCBool:create(beNewbeePop), "beNewbeePop")
    elseif newKey == "confirmNewbeeCastlePop" then
        -- local curView = PopupViewController:call("getCurrentPopupView")
        -- if curView and curView.class and curView.class.__cname == "RaceSettingView" then
        --     return
        -- end
        -- local level = data:getValue()
        -- -- dump("level is:"..tostring(level))
        -- local cmd = castleLevelUpRewardCmd.create(level)
        -- cmd:send()
    elseif newKey == "canGetRewards" then
        -- 获取是否有可领的奖励
        local result = false
        if self.curLevel then
            self.curLevel = tonumber(self.curLevel)
            -- 主城等级
            local mainCityLv = FunBuildController:call("getMainCityLv")
            if mainCityLv == 30 then
                mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
            end

            -- 
            local data = NewbeeCastleController:getXMLData()
            local showLevel = mainCityLv + 2
            for i, info in ipairs(data) do
                local level = tonumber(info.level)
                if level <= showLevel then
                    if (level >= self.curLevel and level <= mainCityLv) then
                        result = true
                        break
                    end
                else
                    break
                end    
            end
        end

        data:setObject(CCBool:create(result), "canGetRewards")
        return
    end
end

function NewbeeCastleController:getXMLData()
    if not self.m_xmlData then
        local data = CCCommonUtilsForLua:getGroupByKey("newbee_castle_reward")
        self.m_xmlData = {}
        for key, info in pairs(data) do
            self.m_xmlData[#self.m_xmlData + 1] = info
        end
        table.sort( self.m_xmlData, function(a, b)
                return tonumber(a.level) < tonumber(b.level)
            end)
    end
    return self.m_xmlData or {}
end
function NewbeeCastleController:getFunOpen()    
    -- if not CCCommonUtilsForLua:isFunOpenByKey("castle_up_new") then 
    --     return false
    -- end
    if not UiCompoentControoller.checkHasInitData() then
        return CCCommonUtilsForLua:isFunOpenByKey("newbee_castle_reward")
    else
        if self.m_funOpenKey == nil then
            self.m_funOpenKey = CCCommonUtilsForLua:isFunOpenByKey("newbee_castle_reward")
        end
        return self.m_funOpenKey
    end
end

function NewbeeCastleController:checkEnableState()
    -- dump("NewbeeCastleController:checkEnableState+++")
    local funOpen = self:getFunOpen()
    local beEnabled = false
    local beReward = false
    -- dump(funOpen, "funOpen+++")
    if funOpen then
        if self.curLevel == nil then
            -- dump(curLevel, "curLevel+++")
            self:getCurRewardLevel()
            return false
        end

        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv == 30 then
            mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
        end

        if CCCommonUtilsForLua:isFunOpenByKey("castle_up_new") then
            beEnabled = mainCityLv <= 29
        else
            beEnabled = atoi(self.curLevel) <= 30
        end
    end
    -- dump(beEnabled, "beEnabled+++")
    return beEnabled, beReward
end

function NewbeeCastleController:getLevelReward()
    local function _callBack(data)
        -- dump(data, "NewbeeCastleController:getLevelReward is: ")
        createTableFlyReward(data.reward)
        self.curLevel = self.curLevel + 1
        CCSafeNotificationCenter:call("postNotification", self.getRewardNotifyKey)

        -- 更新顶部提示数量
        if not CCCommonUtilsForLua:isFunOpenByKey("castle_up_new") then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("integrateNewbornCastle"), "1")
            CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
        end
    end
    local cmd = castleLevelUpRewardCmd.create(self.curLevel, _callBack)
    cmd:send()

    -- self.curLevel = self.curLevel + 1
    -- CCSafeNotificationCenter:call("postNotification", self.getRewardNotifyKey)
end

return NewbeeCastleController