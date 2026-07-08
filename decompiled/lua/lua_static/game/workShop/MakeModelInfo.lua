--@Description: 炼金坊锻造模型信息,一个模型中有5个槽位，槽位需要解锁后吞噬材料去生产关联道具
--@Author: HanXiaoQiang
--@Date: 2019-07-31 16:20:17
local MakeModelInfo = class("MakeModelInfo") --type类型信息
local SingleModel = class("SingleModel") --单个模版信息
---------------------------MakeModelInfo---------------------------
function MakeModelInfo:ctor(type)
    self.type = type
    self.modelTitle = ""
    self.titleBG = ""
    self.titleIcon = ""
    self.modelArr = {}
end

function MakeModelInfo:setServerData(data)
    table.sort( data, function(a,b) 
        return tonumber(a.color) < tonumber(b.color)
    end)
    for _,info in pairs(data) do        
        local model = SingleModel:create(self.type,info)
        table.insert(self.modelArr,model)
    end    
end

--获取标题
function MakeModelInfo:getModelTitle()
    if self.modelTitle == "" then
        self.modelTitle = self.modelArr[1].type_title
    end
    return self.modelTitle
end
--标题背景
function MakeModelInfo:getTitleBG()
    if self.titleBG == "" then
        self.titleBG = self.modelArr[1].title_backdrop
    end
    return self.titleBG
end
--标题图标
function MakeModelInfo:getTitleIcon()
    if self.titleIcon == "" then
        self.titleIcon = self.modelArr[1].title_icon
    end
    return self.titleIcon
end

--获取已解锁的模型数量  
function MakeModelInfo:getUnLockCount()
    local unLockNum = 0
    for k,v in pairs(self.modelArr) do
        if not v.unlock then
            unLockNum = unLockNum + 1
        end
    end
    return unLockNum
end

function MakeModelInfo:setUnLockModelByColor(color)
    if not color then return end
    for k,v in pairs(self.modelArr) do
        if v.color == color then
            v.unlock = false
            v.star = 1
            break
        end
    end
end

--获取单个模型的信息
function MakeModelInfo:getModelInfoByIndex(index)
    if not index then
        return
    end
    if index > 0 and index < #self.modelArr then
        return self.modelArr[index]
    end
end
---------------------------MakeModelInfo---------------------------

---------------------------SingleModel---------------------------
function SingleModel:ctor(type)
    self.type = type
    self.convcs = 0 --熟练度
    self.goodsId = "" --产出的道具id
end

function SingleModel:create(type,info)    
    local model = SingleModel.new(type)
    model:initModelInfo(info)
    return model
end

function SingleModel:initModelInfo(info)
    self.color = tonumber(info.color)
    self.goodsId = info.goodsId or self.goodsId
    self.convcs = info.convcs or self.convcs
    if not info.star then --后端不传star表示该槽位未解锁
        self.unlock = true        
        info.star = 1
    end

    self.star = tonumber(info.star)    
    self.key = self.type.."_"..self.color.."_"..self.star
    local xmlInfo = require("game.workShop.AlchemyHouseController").getInstance():getModelXMLDataByKey(self.key)
    if xmlInfo then
        for k,v in pairs(xmlInfo) do
            --xml表数据只添加不覆盖
            if not info[k] then
                self[k] = v
            end
        end
    end
end

function SingleModel:resetModelInfo()
    self.key = self.type.."_"..self.color.."_"..self.star
    local xmlInfo = require("game.workShop.AlchemyHouseController").getInstance():getModelXMLDataByKey(self.key)
    if xmlInfo then
        for k,v in pairs(xmlInfo) do
            if type(self[k]) == type(v) then
                self[k] = v 
            end
        end
    end
end

function SingleModel:getUnlockCondictions()
    local res = {}
    if self.needGoods then
        local tempTbl = string.split(self.needGoods,"|")
        local costGoods = {}
        for k,v in pairs(tempTbl) do
            local goodsInfo = string.split(v,";")
            costGoods[#costGoods+1] = {id = tonumber(goodsInfo[1]),num = tonumber(goodsInfo[2])}
        end
        res.costGoods = costGoods
    end
    if self.condition then
        local type = CCCommonUtilsForLua:getPropByIdGroup("smelt_goods_model",self.condition,"type")
        local color = CCCommonUtilsForLua:getPropByIdGroup("smelt_goods_model",self.condition,"color")
        local star = CCCommonUtilsForLua:getPropByIdGroup("smelt_goods_model",self.condition,"star")
        res.prevCondiction = {type=type,color = color, star = star}
    end
    return res

end

---------------------------SingleModel---------------------------
return MakeModelInfo