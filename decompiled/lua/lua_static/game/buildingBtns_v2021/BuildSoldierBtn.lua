--[[
    兵营菜单基类
]]
local UnlockConditionSettingStore = require("unlock_system.UnlockConditionSettingStore")
local UnlockController = require("unlock_system.UnlockController")

local BuildSoldierBtn = class("BuildSoldierBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function BuildSoldierBtn:ctor(param)
    BuildSoldierBtn.super.ctor(self, param)
    self:initCommonBtn()
end

function BuildSoldierBtn:initCommonBtn()
 
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()
    
    -- 训练按钮
    self:addBtn({
        icon = "shangBing.png",
        text = "102276",    --102276=训练
        btnKey = "soldier",
        needGuide = true,
        callback = function ()
            self:hideSelf()
            
            CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create(string.format("BU_%d_soldier", self.buildType)))
            local serverType = GlobalData:call("shared"):getProperty("serverType")
            if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
                CCSafeNotificationCenter:postNotification("msg_dragon_worldcup_train")
                return
            end
            
            if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
                local view = Drequire("game.productionSoldier.ProductionSoldierView_v2025"):create(tonumber(self.buildKey))
                PopupViewController:call("addPopupInView", view)
            else 
                local view = Drequire("game.productionSoldier.ProductionSoldierView"):create(tonumber(self.buildKey))
                PopupViewController:call("addPopupInView", view)
            end 
            -- local view = Drequire("game.productionSoldier.ProductionSoldierView"):create(tonumber(self.buildKey))
            -- PopupViewController:call("addPopupInView", view)
            LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "train")
        end
    })

    -- 兵种进阶
    self:addArmyUpBtn()

    -- 军团降临
    self:addTrainingActivityBtn()

    self:addSoldierTrainingBtn()
end

-- 兵种进阶按钮
function BuildSoldierBtn:addArmyUpBtn()
    local isArmyUpOpen = false
    if isFunOpenByKey("army_up") then
        local dict = CCDictionary:create()
        require("game.army.ArmyController"):fireEventRef("isOpen", dict)
        isArmyUpOpen = dict:valueForKey("state"):intValue() > 0
    end

    if isArmyUpOpen then
        -- 解锁条件判定 (army_up_feature_unlock_condition)
        local scatter = UnlockConditionSettingStore.getScatterByName("army_up_feature_unlock_condition")
        if scatter ~= "" then
            local unlocked = UnlockController.getInstance():checkWithDetail({
                scatter_spec_detail = scatter,
            })
            if not unlocked then
                isArmyUpOpen = false
            end
        end
    end

    if isArmyUpOpen then
        -- 兵种进阶按钮
        self:addBtn({
            icon = "ICON_armyUp.png",
            text = "101547",    --101547=兵种进阶
            btnKey = "armyUp",
            callback = function ()
                self:hideSelf()
                
                local dict = CCDictionary:create()
                dict:setObject(CCInteger:create(self.buildType), "buildType")
                require("game.army.ArmyController"):fireEventRef("openUI", dict)
                LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "upgradeArmy")
            end,
            afterCreateCall = function(rootNode)
                local dict = CCDictionary:create()
                ArmyController:fireEventRef("hasGem", dict)
                local state = 0
                if dict:objectForKey("state") then
                    state = dict:valueForKey("state"):intValue()
                end
        
                if state == 1 then
                    local particleNode = CCNode:create()
                    for i = 1, 2 do
                        local particle = ParticleController:call("createParticleForLua", string.format("particle/QueueGlow_%d", i))
                        if particle then
                            particleNode:addChild(particle)
                        end
                    end
                    -- local rootNode = self:getNodeByKey("armyUp")
                    local icon = rootNode:getChildByTag(99)
                    icon:addChild(particleNode)
                    local size = icon:getContentSize()
                    particleNode:setPosition(size.width/2, size.height/2)
                end
            end
        })
    end
end

-- 军团降临限时活动
function BuildSoldierBtn:addTrainingActivityBtn()
    local dict = CCDictionary:create()
    require("game.army.ArmyController"):fireEventRef("isOpen", dict)
    isArmyUpOpen = dict:valueForKey("state"):intValue() > 0

    local TrainingTroopsController = require('game.Training.troops.TrainingTroopsController')
    local isTrainingTroopsOpen = TrainingTroopsController.getInstance():isOpen()

    -- 军团降临限时活动开关
    if isTrainingTroopsOpen then
        self:addBtn({
            icon = "icon_trainingTroops.png",
            text = "182073",    --182073=军团集结
            callback = function ()
                self:hideSelf()
                
                CCLoadSprite:call("loadDynamicResourceByName", "TrainingTroop_face")
                local view = Drequire('game.Training.troops.TrainingTroopsView').create()
                PopupViewController:addPopupInView(view)
            end
        })
    end
end

function BuildSoldierBtn:addSoldierTrainingBtn()
    if not CCCommonUtilsForLua:isFunOpenByKey("new_army_up") then
        return
    end
    self:addBtn({
        icon = "ICON_trainingUp.png",
        text = "361200",    --101547=兵种进阶
        btnKey = "armyUp",
        callback = function ()
            self:hideSelf()
            local view = Drequire('game.SoldierTraining.SoldierTrainingView'):create(self.buildType, self.buildKey)
            PopupViewController:addPopupInView(view)
        end
    })
end

return BuildSoldierBtn