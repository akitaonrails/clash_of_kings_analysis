
local DragonBagShopRedQuery = class("DragonBagShopRedQuery")

function DragonBagShopRedQuery:ctor()
    self.shopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
    self.redModel = self.shopMgr:getRedModel()
end

function DragonBagShopRedQuery:checkHaveRedDots(page, key)
    if not self:checkOpen() then
        return false
    end
    if not self:getLocalShowAllRedDot() then
        return false
    end
    if page == nil then
        local redAllDataTbl = self.redModel.redAllDataTbl
        if not table.isNilOrEmpty(redAllDataTbl) then
            for key, value in pairs(redAllDataTbl) do
                if value == 1 and self:getRedModelLocalShow(key) then
                    return true
                end
            end
        end
    elseif key == nil then
        local onePageData = self.redModel.pageRedData[page]
        if not table.isNilOrEmpty(onePageData) then
            for key, value in pairs(onePageData) do
                if value == 1 and self:getRedModelLocalShow(key) then
                    return true
                end
            end
        end
    else
        local pageData = self.redModel.pageRedData
        return pageData and pageData[page] and pageData[page][key] == 1 and self:getRedModelLocalShow(key)
    end
    return false
end

function DragonBagShopRedQuery:getRedModelLocalShow(key)
    return self.redModel:getRedLocalData(key)
end

function DragonBagShopRedQuery:getLocalShowAllRedDot()
    return self.redModel:getRedLocalData("all")
end

function DragonBagShopRedQuery:checkOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("tips_dragon_store_mall_open")
    -- return true
end

return DragonBagShopRedQuery