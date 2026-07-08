local DragonBagShopController = class("DragonBagShopController")
local _instance = nil
function DragonBagShopController.getInstance()
    if _instance == nil then
        _instance = DragonBagShopController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function DragonBagShopController:ctor()
    self.eventTbl = {
        ["redChangeEvent"] = "dragon_bag_shop_red_change"
    }
end

function DragonBagShopController:purge()
    self.redCommond = nil
    self.redModel = nil
    self.redQuery = nil
end

function DragonBagShopController:getRedCommod()
    if not self.redCommond then
        self.redCommond = require("game.NewDragon.DragonBag.DragonBagShopRedCommond"):create()
    end
    return self.redCommond
end

function DragonBagShopController:getRedModel()
    if not self.redModel then
        self.redModel = require("game.NewDragon.DragonBag.DragonBagShopRedModel"):create()
    end
    return self.redModel
end

function DragonBagShopController:getRedQuery()
    if not self.redQuery then
        self.redQuery = require("game.NewDragon.DragonBag.DragonBagShopRedQuery"):create()
    end
    return self.redQuery
end

function DragonBagShopController:getRedChangeEvent()
    return self.eventTbl["redChangeEvent"]
end

function DragonBagShopController:getDragonCoinItemId()
    return "36011472"
end

return DragonBagShopController