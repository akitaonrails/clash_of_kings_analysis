
local DragonBagShopRedCommond = class("DragonBagShopRedCommond")

function DragonBagShopRedCommond:ctor()
    self.shopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
    self.redModel = self.shopMgr:getRedModel()
end

function DragonBagShopRedCommond:onPushShopRedMsg(data)
    self.redModel.redAllDataTbl = {}
    for key, value in pairs(data) do
        self:setRedModelData(value.targetId)
    end
end

function DragonBagShopRedCommond:setRedModelData(key)
    self.redModel:setRedShowData(key)
    gNotifierCenter:trigger(self.shopMgr:getRedChangeEvent())
end

function DragonBagShopRedCommond:setRedModelLocalShow(key, state)
    state = state or not self.redModel:getRedLocalData(key)
    if key == 'all' then
        self:setAllRedLocalShow()
        return
    elseif state then
        self.redModel:setRedLocalData("all", true)
    else
        local isFind = false
        for k,_ in pairs(self.redModel.redAllDataTbl) do
            if k ~= key and self.redModel:getRedLocalData(k) then
                isFind = true
            end
        end
        if not isFind then
            self.redModel:setRedLocalData("all", false)
        end
    end
    self.redModel:setRedLocalData(key, state)
    gNotifierCenter:trigger(self.shopMgr:getRedChangeEvent())
end

function DragonBagShopRedCommond:setAllRedLocalShow()
    local curState = not self.redModel:getRedLocalData("all")
    self.redModel:setAllRedLocalData(curState)
    self.redModel:setRedLocalData("all", curState)
    gNotifierCenter:trigger(self.shopMgr:getRedChangeEvent())
end

function DragonBagShopRedCommond:parseShopRedData(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.redModel:resetModelData()
    for _,v in ipairs(data) do
        if v.m_info then
            local info = v.m_info
            local page = info.page
            local mark = 0
            if utils.getItemNum(self.shopMgr:getDragonCoinItemId()) >= info.price
            and (info.buyTimes == 0 or info.alreadyBuyTimes< info.buyTimes) then
                mark = 1
            end
            self.redModel:setPageRedDotData(page, info.targetId, mark)
        end
    end
    gNotifierCenter:trigger(self.shopMgr:getRedChangeEvent())
end

return DragonBagShopRedCommond