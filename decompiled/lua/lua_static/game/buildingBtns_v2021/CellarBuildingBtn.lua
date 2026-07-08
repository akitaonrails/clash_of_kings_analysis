--仓库
local CellarBuildingBtn = class("CellarBuildingBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function CellarBuildingBtn:create(param)
    local btn = CellarBuildingBtn.new(param)
    btn:initBtn()    
    return btn
end

function CellarBuildingBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 联盟宝藏
    if AllianceDailyController:call("isSwitchOpen") and GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        self:addBtn({
            icon = "alliance_dail_quest_b.png",
            btnKey = "allianceTreasure",
            text = "134000", -- 134000=联盟宝藏
            callback = function()
                self:hideSelf()
                
                if not GlobalData:call("shared"):getProperty("playerInfo"):call("isInSelfServer") then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("102531"))
                else
                    local limit = AllianceDailyController:call("getInstance"):getProperty("conditionPublishLevel")
                    if FunBuildController:call("getMainCityLv") >= limit and GlobalData:call("getPlayerInfo"):call("isInAlliance") then
                        local dict = CCDictionary:create()
                        dict:setObject(CCString:create("AllianceDailyPublishView"), "name")
                        LuaController:call("openPopViewInLua", dict)
                    else
                        CCCommonUtilsForLua:call("flyHint", "", "", getLang("134068", CC_ITOA(limit)))
                    end
                end
            end,
        })
    end

    -- 资源
    if GlobalData:call("shared"):getProperty("fun_bindRes_switch") then
        self:addBtn({
            icon = "res_bind_enter_icon.png",
            btnKey = "resource",
            text = "139509", -- 139509=资源
            callback = function()
                self:hideSelf()
                
                local view = Drequire("game.CommonPopup.UseResToolView"):create(WorldResourceType.Wood, false)
                PopupViewController:addPopupInView(view)
            end,
        })
    end
    
    local goldenTouchIns = require('game.activity.GoldenTouch.GoldenTouchMgr').getInstance()
    if goldenTouchIns:isActivityOpen() then
        self:addCustomBtn(function (  )
            return goldenTouchIns:isActivityOpen()
        end,nil,'icon_GoldenTouch.png','icon_buildExtension.png','52145667','GoldenTouchEntry',function (  )
            goldenTouchIns:showView()
        end)
    end
end

return CellarBuildingBtn