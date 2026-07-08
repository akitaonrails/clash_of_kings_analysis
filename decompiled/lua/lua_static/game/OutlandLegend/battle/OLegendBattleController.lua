---- 异界传奇
local OLegendBattleController = class("OLegendBattleController")
local _OLegendBattleInstance = nil
local OL_Controller = require("game.OutlandLegend.OutlandLegendController"):getInstance()

function OLegendBattleController.getInstance()
    if not _OLegendBattleInstance then
        _OLegendBattleInstance = OLegendBattleController.new()
        _OLegendBattleInstance:init()
    end

    return _OLegendBattleInstance
end

function OLegendBattleController:ctor()
    --监听消息
end

function OLegendBattleController:init()
    self.mEnergy = -1 --体力
    self.mActionNumMax = 0

    self.mActionConsumption = 1 --  行动力消耗
    self.mEnergyConsumption = 0 --体力消耗过

    self.mLastRegainEnergyTime = 0 -- 上次体力恢复时间

    self.mFightInfo = {}
    self.mFightEffect = {}
    self.mMasterGroup = {}
    self.masterEffectArr = {} -- 作用号

    self.battleModle = require("game.OutlandLegend.battle.OLegendBattleModle"):create()

    self.mFightEffect.luck = 0
    self.mFightEffect.powerBonus = 0
    self.mFightEffect.power = 0

    self.equipRecommend = {}
    self.equipRecommend.tps = "" -- 无怪展示多语言
    self.equipRecommend.power_type = "" -- 推荐武器系列，配特性123，支持配多
    self.equipRecommend.armor = "" -- 推荐防具，支持配多
    self.equipRecommend.assistance = "" -- 推荐副武器，支持配多
    self.equipRecommend.rintelligence = "" -- 推荐情报，支持配多

    self.forceGotoPointId = ""
end

function OLegendBattleController:refreshEquipRecommend(tbl)
    self.equipRecommend.tps = tbl.tips or ""
    self.equipRecommend.power_type = tbl.recommend_power_type or ""
    self.equipRecommend.armor = tbl.recommend_armor or ""
    self.equipRecommend.assistance = tbl.recommend_assistance or ""
    self.equipRecommend.rintelligence = tbl.recommend_intelligence or ""
end

function OLegendBattleController:getNoneEnemyTips()
    return self.equipRecommend.tps
end

function OLegendBattleController:getEquipRecommend(type)
    local arrStr = ""
    if type == OLegendItemController.BagType.Weapon then
        arrStr = self.equipRecommend.power_type
    elseif type == OLegendItemController.BagType.Armor then
        arrStr = self.equipRecommend.armor
    elseif type == OLegendItemController.BagType.SecondaryWeapon then
        arrStr = self.equipRecommend.assistance
    elseif type == OLegendItemController.BagType.Intelligence then
        arrStr = self.equipRecommend.rintelligence
    end

    return arrStr
end
--因为可能需增加 effect 需要包装一下
function OLegendBattleController:getActionNumMax()
    self.mActionNumMax = OL_Controller:getBase_action_max()
    return self.mActionNumMax
end

-- 可能要展示，先溜口，后续优化
function OLegendBattleController:getEnergyConsumption()
    self.mActionNumMax = OL_Controller:getBase_action_max()
    return self.mActionNumMax
end

function OLegendBattleController:getBattleModle()
    return self.battleModle
end

function OLegendBattleController:isEquipedByItem(itemId)
    local item = OLegendItemController:getInstance():getItemModle():getItemConfig(itemId)
    if not item then
        return false
    end
    local equipedItem = self:getEquipedItemId(tonumber(item.type))

    return equipedItem and equipedItem == itemId
end

function OLegendBattleController:getEquipedItemData(type)
    local itemId = self:getEquipedItemId(type)

    return OLegendItemController:getInstance():getItemModle():getItemById(itemId)
end

function OLegendBattleController:getRegainEnergyTime()
    local data = OL_Controller:getOutlandLegendModle():getSetings_energy()
    local nowTime = getTimeStamp()
    local ds = self.mLastRegainEnergyTime / 1000 + data.recovery_time + 2 - nowTime

    return ds
end
function OLegendBattleController:getEquipedItemId(type)
    if type == OLegendItemController.BagType.Weapon then
        return self.mFightInfo.mainWeapon
    elseif type == OLegendItemController.BagType.Armor then
        return self.mFightInfo.armor
    elseif type == OLegendItemController.BagType.SecondaryWeapon then
        return self.mFightInfo.subWeapon
    elseif type == OLegendItemController.BagType.Intelligence then
        return self.mFightInfo.intelligence
    end
end

-- 返回：energy (Int)
-- 描述：用户当前的体力值。

-- mainWeapon (String)
-- 描述：用户装备的主武器。

-- armor (String)
-- 描述：用户装备的防具。

-- subWeapon (String)
-- 描述：用户装备的副武器。

-- intelligence (String)
-- 描述：情报（可能指策略或智力的因素）。

-- currHero (String)
-- 描述：用户选择的当前英雄。
function OLegendBattleController:setBattleEnemyData(arr)
    local enemyArr = {}

    if arr and arr ~= "" then
        enemyArr = arr
    end
    self.mMasterGroup = {}
    for _, v in pairs(enemyArr) do
        local data = {}
        data.monsterId = v.monsterId
        data.power = tonumber(v.power)
        table.insert(self.mMasterGroup, data)
    end
end

function OLegendBattleController:requestFightPanle(pointId,inMini)
    local params = {
        {"pointId", CCString:create(pointId)},
        {"inMini", CCBool:create(inMini)}
    }

    utils.requestServer(
        "outland.getFightPanel",
        params,
        nil,
        function(tbl)
            self.mFightInfo.energy = tbl.energy
            self.mFightInfo.mainWeapon = tbl.mainWeapon
            self.mFightInfo.armor = tbl.armor
            self.mFightInfo.subWeapon = tbl.subWeapon
            self.mFightInfo.intelligence = tbl.intelligence
            self.mFightInfo.currHero = tbl.currHero

            if tbl.luck and tbl.luck ~= "" then
                self.mFightEffect.luck = tonumber(tbl.luck)
            end

            if tbl.powerBonus and tbl.powerBonus ~= "" then
                self.mFightEffect.powerBonus = tonumber(tbl.powerBonus)
            end

            if tbl.power and tbl.power ~= "" then
                self.mFightEffect.power = tonumber(tbl.power)
            end

            if tbl.powerType and tbl.powerType ~= "" then
                self.mFightEffect.powerType = tonumber(tbl.powerType)
            end

            if tbl.location and tbl.location ~= "" then
                self.mFightEffect.location = tbl.location
            end

            self.masterEffectArr = tbl.effectArr or {}

            self:setBattleEnemyData(tbl.monsters)

            self:refreshEquipRecommend(tbl)

            local oldPoint = OL_Controller.currPointId
            OL_Controller.currPointId = tbl.levelId

            gNotifierCenter:trigger("outlandLegend_refreshFight", {unSelectPoint = oldPoint})
            gNotifierCenter:trigger(
                "outlandLegend_IntoFight",
                {miniType = tbl.miniType, miniInfo = tbl.miniInfo, levelId = tbl.levelId}
            )
        end
    )
end

function OLegendBattleController:updateEnergy(tbl)
    if tbl.energy ~= nil then
        self.mEnergy = tonumber(tbl.energy)
    end
    if tbl.lastRegainEnergyTime ~= nil then
        self.mLastRegainEnergyTime = tonumber(tbl.lastRegainEnergyTime)
    end
    gNotifierCenter:trigger("outlandLegend_UpdateEnergy")
end

function OLegendBattleController:requestEnergy()
    local params = {}
    utils.requestServer(
        "outland.getEnergy",
        params,
        nil,
        function(tbl)
            self:updateEnergy(tbl)
        end
    )
end

function OLegendBattleController:requestFight(pointId, ationNum)
    local params = {
        {"pointId", CCString:create(pointId)},
        {"fightTimes", CCInteger:create(ationNum)}
    }
    utils.requestServer(
        "outland.fight",
        params,
        nil,
        function(tbl)
            Dprint("")
            gNotifierCenter:trigger("outlandLegend_fightResult", tbl)
            gNotifierCenter:trigger("outlandLegend_fightEnd")
        end,
        nil,
        nil,
        function(tbl)
            if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
                LuaController:flyHint("", "", getLang(tbl.errorCode))
            end
            gNotifierCenter:trigger("outlandLegend_fightEnd")
        end
    )
end
function OLegendBattleController:oLegendBattle_push(event, data)
    if event == "push.outland.monster.group" or event == "push.outland.equipment" then
        if data.luck and data.luck ~= "" then
            self.mFightEffect.luck = tonumber(data.luck)
        end

        if data.powerBonus and data.powerBonus ~= "" then
            self.mFightEffect.powerBonus = tonumber(data.powerBonus)
        end

        if data.power and data.power ~= "" then
            self.mFightEffect.power = tonumber(data.power)
        end

        if data.powerType and data.powerType ~= "" then
            self.mFightEffect.powerType = tonumber(data.powerType)
        end

        if data.location and data.location ~= "" then
            self.mFightEffect.location = data.location
        end

        if data.effectArr and data.effectArr ~= "" then
            self.masterEffectArr = data.effectArr
        end
        self:setBattleEnemyData(data.monsters) 
        self:refreshEquipRecommend(data)

        self.mFightInfo.mainWeapon = data.mainWeapon or ""

        self.mFightInfo.armor = data.armor or ""

        self.mFightInfo.subWeapon = data.subWeapon or ""

        self.mFightInfo.intelligence = data.intelligence or ""

        gNotifierCenter:trigger("outlandLegend_updateEquipment")
        gNotifierCenter:trigger("outlandLegend_UpdateFightEffect")
    end
end

return OLegendBattleController
