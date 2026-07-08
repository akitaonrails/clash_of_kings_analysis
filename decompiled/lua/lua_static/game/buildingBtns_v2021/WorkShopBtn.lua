--作坊
local WorkShopBtn = class("WorkShopBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function WorkShopBtn:create(param)
    local btn = WorkShopBtn.new(param)
    btn:initBtn()    
    return btn
end

function WorkShopBtn:initBtn()
    CCLoadSprite:call("doResourceByCommonIndex", 4, true)
    self.param:setObject(CCString:create(getLang("102379")), "title")
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    local callback = function()
        self:hideSelf()
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        if layer then
            layer:call("setUnMoveScence", false)
            layer:call("onMoveToBuildAndOpen", tonumber(self.buildKey),2) 
        end
        local useLua = CCCommonUtilsForLua:call("isTestPlatformAndServer", "tool_create_ui")
        if useLua then
            local view = require("game.equipment.ToolCreateView"):create()
            PopupViewController:addPopupView(view)
        else
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("OpenToolCreateView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end
    end
    self:addBtn({
        icon = "icon_workShop.png",
        text = "102379",   --102379=作坊
        bindName = "430000_PUW_1",
        callback = callback
    })
    
    --9711222=炼金工坊
    if not (isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("alchemy_workshop_formula_open")) then
        local callback2 = function()
            self:hideSelf()
            if CCCommonUtilsForLua:isFunOpenByKey("alchemy_workshop_formula_open") then
                local view = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopView"):create()
                PopupViewController:addPopupInView(view)
            else
                local view = Drequire("game.workShop.AlchemyHouseView"):create()
                PopupViewController:addPopupInView(view)
            end
        end
        self:addBtn({
            icon = "icon_alchemyHouse.png",
            text = "9711222",   
            callback = callback2
        })
    end
end

return WorkShopBtn