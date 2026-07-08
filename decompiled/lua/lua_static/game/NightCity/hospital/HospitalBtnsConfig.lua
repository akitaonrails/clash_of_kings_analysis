local UnlockConditionSettingStore = require("unlock_system.UnlockConditionSettingStore")
local UnlockController = require("unlock_system.UnlockController")

local HospitalBtnsConfig = class("HospitalBtnsConfig", Drequire("game.NightCity.building.NCBtnsConfigBase"))

function HospitalBtnsConfig:addFunBtn()
    if ArkhamFactoryController:isOpen() then
        local scatter = UnlockConditionSettingStore.getScatterByName("arkham_feature_unlock_condition")
        if scatter ~= "" then
            local unlocked = UnlockController.getInstance():checkWithDetail({
                feature_key = "arkham_feature",
                scatter_spec_detail = scatter,
            })
            if not unlocked then
                return
            end
        end
        -- 阿卡姆炼金实验工厂
        local param = {
            icon = "akamu_dixialianjingongchang.png",
            text = "672451",
            callback = function ()
                SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
                ArkhamFactoryController:open()

                self:hideBtnsView()
            end
        }
        table.insert(self.m_dataList, param)
    end
end

return HospitalBtnsConfig