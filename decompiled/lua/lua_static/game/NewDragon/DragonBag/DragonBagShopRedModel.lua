local DragonBagShopRedModel = class("DragonBagShopRedModel")

local LocalKeyStr = "DragonBagShopRedModel_"
function DragonBagShopRedModel:ctor()
    self.redAllDataTbl = {}
    self.pageRedData = {}
end

function DragonBagShopRedModel:resetModelData()
    self.redAllDataTbl = {}
    self.pageRedData = {}
end

function DragonBagShopRedModel:setRedShowData(key, value)
    if string.isNilOrEmpty(key) then
        return
    end
    self.redAllDataTbl[key] = value or 1
end

function DragonBagShopRedModel:getRedShowData(key)
    if string.isNilOrEmpty(key) then
        return false
    end
    return self.redAllDataTbl[key] == 1
end

function DragonBagShopRedModel:setRedLocalData(key, curState)
    if string.isNilOrEmpty(key) then
        return
    end
    local saveKey = LocalKeyStr .. key
    cc.UserDefault:getInstance():setBoolForKey(saveKey, curState)
end

function DragonBagShopRedModel:setAllRedLocalData(curState)
    for k,_ in pairs(self.redAllDataTbl) do
        cc.UserDefault:getInstance():setBoolForKey(LocalKeyStr .. k, curState)
    end
end

function DragonBagShopRedModel:getRedLocalData(key)
    if string.isNilOrEmpty(key) then
        return true
    end
    local saveKey = LocalKeyStr .. key
    return cc.UserDefault:getInstance():getBoolForKey(saveKey, true)
end

function DragonBagShopRedModel:setPageRedDotData(page, key, num)
    local onePageData = self.pageRedData[page] or {}
    onePageData[key] = num
    self.pageRedData[page] = onePageData
    self:setRedShowData(key, num)
end

return DragonBagShopRedModel