--[[
    FengYunBangView
    风云榜
]]

local FengYunBangView = class("FengYunBangView", PopupBaseView)

function FengYunBangView:create()
    local view = FengYunBangView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "FengYunBang_face")
    Drequire("game.FengYunBang.FengYunBangView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function FengYunBangView:initView()
    local data = {}

    -- 招募之神
    if CCCommonUtilsForLua:isFunOpenByKey("general_rank") then
        local HeroRecruitRankCtl = require("game.hero.NewUI_v2.HeroRecruitRankController").getInstance()
        
        table.insert(data, {
            tableView = self.ui.m_tableView,
            icon = "fengyunbang_hero.png",
            name = "660001",    -- 660001=招募之神
            notification = "MSG_HERORECRUIT_RANK_DATA",
            getData = function()
                HeroRecruitRankCtl:requestHeroRecruitRankData()
            end,
            getRedPoint = function()
                local rewardData = HeroRecruitRankCtl:getHeroRecruitRankData()
                local count = 0
                for _, reward in ipairs(rewardData or {}) do
                    -- state: 0,不可领，灰色；1,已领取；2,可领取，金色
                    if reward.state == "2" then
                        count = count + 1
                    end
                end
                return count
            end,
            callback = function()
                -- self:closeSelf()
                local view = Drequire("game.hero.NewUI_v2.HeroRecruitRankView"):create()
                PopupViewController:addPopupInView(view)
                LogController:sendUserBehaviorEvent("building", 2, "433000", "recruitmentGod")
            end,
            getEndTime = function()
                return HeroRecruitRankCtl.m_endResultTime/1000
            end
        })
    end

    -- 城建之神
    local cityLv = FunBuildController:call("getMainCityLv")
    if cityLv > 14 and CCCommonUtilsForLua:isFunOpenByKey("building_rank")  then
        -- CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")

        table.insert(data, {
            tableView = self.ui.m_tableView,
            icon = "fengyunbang_build.png",
            name = "195001",    -- 195001=城建之神
            notification = "MSG_BUILD_RANK_DATA",
            getData = function()
                require("game.buildExtension.buildRankAct.BuildRankController").getInstance():requestBuildRankData()
            end,
            getRedPoint = function()
                local rewardData = require("game.buildExtension.buildRankAct.BuildRankController").getInstance():getBuildRankData()
                local count = 0
                for _, reward in ipairs(rewardData or {}) do
                    -- state: 0,不可领，灰色；1,已领取；2,可领取，金色
                    if reward.state == "2" then
                        count = count + 1
                    end
                end
                return count
            end,
            callback = function()
                -- self:closeSelf()
                local view = Drequire("game.buildExtension.buildRankAct.BuildRankMainView"):create()
                if view then
                    PopupViewController:addPopupInView(view)
                end        
            end
        })
    end
    
    -- 锻造之神
    if isFunOpenByKey("equipment_rank") then
        table.insert(data, {
            tableView = self.ui.m_tableView,
            icon = "fengyunbang_equip.png",
            name = "221118",    -- 221118=锻造之神
            notification = "MSG_EQUIPMENT_RANK_DATA",
            getData = function()
                require("game.equipment.EquipRank.EquipmentRankController").getInstance():requestEquipmentRankData()
            end,
            getRedPoint = function()
                local rewardData = require("game.equipment.EquipRank.EquipmentRankController").getInstance():getEquipmentRankData()
                local count = 0
                for _, reward in ipairs(rewardData or {}) do
                    -- state: 0,不可领，灰色；1,已领取；2,可领取，金色
                    if reward.state == "2" then
                        count = count + 1
                    end
                end
                return count
            end,

            callback = function()
                -- self:closeSelf()
                local view = Drequire("game.equipment.EquipRank.EquipmentInfoView"):create()
                PopupViewController:addPopupInView(view)
                LogController:sendUserBehaviorEvent("building", 2, "429000", "forgingGod")
            end
        })
    end

    self.ui:setTableViewDataSource("m_tableView", data)
    return true
end

function FengYunBangView:onEnter()
    self:setTitleName(getLang("52228093")) --  52228093=风云榜
end

function FengYunBangView:onExit()
    
end

function FengYunBangView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

return FengYunBangView