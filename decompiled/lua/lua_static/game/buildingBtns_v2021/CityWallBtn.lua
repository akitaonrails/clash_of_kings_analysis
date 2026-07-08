--城墙按钮
local CityWallBtn = class("MainCityFunBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function CityWallBtn:create(param)
    local btn = CityWallBtn.new(param)
    btn:initBtn()    
    return btn
end

function CityWallBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 防御按钮
    self:addBtn({
        icon = "cityDef_icon.png",
        text = "102140",    -- 102140=防御
        -- btnKey = "cityDef",
        callback = function()
            self:hideSelf()
            
            -- open_LuaCityDefenseView
            local lua_path = "game.cityDefense.LuaCityDefenseView"
            package.loaded[lua_path] = nil
            require(lua_path)
            LuaCityDefenseView:create({itemId = FUN_BUILD_MAIN_CITY_ID})

            LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "defense")
        end
    })

    -- 英雄官职按钮
    self:addHeroOfficeBtn()
    
    self:addExtensionBtn()

    self:addDefendBtn()
end

-- 英雄官职按钮
function CityWallBtn:addHeroOfficeBtn()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    local lvOK = false
    if isFunOpenByKey("hero_official_revise") then
        local lvLimit = CCCommonUtilsForLua:getPropByIdGroup("building", CC_ITOA(FUN_BUILD_WALL), "garrison_btn_unlock")
        lvOK = mainCityLv >= atoi(lvLimit)
    else
        lvOK = mainCityLv >= 16
    end

    if isFunOpenByKey("general_official") and lvOK then
        self:addBtn({
            icon = "heroOffice.png",
            text = "169903",    -- 169903=英雄官职
            -- btnKey = "heroOffice",
            callback = function()
                self:hideSelf()
                
                if isFunOpenByKey("general_official") then
                    local view = Drequire("game.hero.NewHeroGarrison.HeroGarrisonView_new"):create()
                    PopupViewController:addPopupInView(view)
                    LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "heroOfficial")
                end
            end
        })
    end
end

--城墙阵法驻守
function CityWallBtn:addDefendBtn()
    --defend_city_fast_settings_open 开关 
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainNew_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
    self:addCustomBtn(function ()
        return CCCommonUtilsForLua:isFunOpenByKey("defend_city_fast_settings_open")
        -- return true
    end, "TheHeavens_face",'zhanjishu_icon.png','zhanjishu_icon.png', "369994",'walldefend',function (  )  --369994=守城阵法
        self:hideSelf()
           
          local dict = CCDictionary:create()
         
          dict:setObject(CCString:create("cityDefenseBook"), "type")
          local battleBookUuid = BattleBookCtl.getInstance():getGuardBookUuid()
           BattleBookCtl.getInstance():showBattleBookSelectView( battleBookUuid,dict)
        -- local view = Drequire("game.cityDefense.CityDefenseBookSelectView"):create()
        -- PopupViewController:addPopupView(view)
    end)
end

return CityWallBtn