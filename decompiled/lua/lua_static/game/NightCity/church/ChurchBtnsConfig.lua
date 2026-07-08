local ChurchBtnsConfig = class("ChurchBtnsConfig", Drequire("game.NightCity.building.NCBtnsConfigBase"))

function ChurchBtnsConfig:addFunBtn()
    -- 永夜军强化按钮(你被强化了快去送)
    local param = {
        icon = "glory6Improve.png",
        text = "52226987",
        callback = function ()
            if DynamicResourceController2:call("checkDynamicResource", "glory6") then
                local unlock = false
                local _buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY_IMPROVE)
                if _buildId > 0 then
                    local _buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", _buildId)
                    if _buildInfo then
                        local gloryUnlockType = _buildInfo:getProperty("gloryUnlockType")
                        local gloryUnlockValue = _buildInfo:getProperty("gloryUnlockValue")
                        local gloryUnlock = _buildInfo:getProperty("gloryUnlock")
                        --获取祷告礼堂士兵的强化信息
                        if not (gloryUnlock == false and gloryUnlockType ~= "" and gloryUnlockValue ~= "") then
                            unlock = true
                        end
                    end
                end

                if unlock then
                    local view = Drequire("game.NightCity.church.NCChurchView").new()
                    PopupViewController:addPopupInView(view)
                else
                    LuaController:flyHint("", "", getLang("52227032"))
                end
            else
                LuaController:flyHint("", "", getLang("E100091"))
                DynamicResourceController2:call("bringFront", "glory6")
            end

            self:hideBtnsView()
        end
    }
    table.insert(self.m_dataList, param)
    if CCCommonUtilsForLua:isFunOpenByKey("night_pet_fetters") then
        --魔物图鉴
        CCLoadSprite:call("loadDynamicResourceByName", "NCPetAtlas_face")
        local param = {
            icon = "tujian_icon.png",
            text = "52237445",   
            callback = function ()
                require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance():showPopView()
                self:hideBtnsView()
            end,
            getRedCnt = function ()
                return require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance():getRedCnt()
            end
        }
        table.insert(self.m_dataList, param)
    end
 
end

return ChurchBtnsConfig
