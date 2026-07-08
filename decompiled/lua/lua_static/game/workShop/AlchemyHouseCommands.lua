local AlchemyHouseCommands = class("AlchemyHouseCommands")

--------------------------COMMAND------------------------------------
--获取炼金模板界面
local GetAlchemyHouseDataCmd = class("GetAlchemyHouseDataCmd",LuaCommandBase)
function GetAlchemyHouseDataCmd.req()
    local ret = GetAlchemyHouseDataCmd.new()    
    ret:initWithName("smeltGoods.getView")
    ret:send()
end
function GetAlchemyHouseDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    require("game.workShop.AlchemyHouseController").getInstance():parseBaseData(tbl)
    return true
end

--解锁炼金模板
local ReqSmeltGoodsUnlockCmd = class("ReqSmeltGoodsUnlockCmd",LuaCommandBase)
function ReqSmeltGoodsUnlockCmd.req(type,color)
    local ret = ReqSmeltGoodsUnlockCmd.new()    
    ret:initWithName("smeltGoods.unlock")
    ret:putParam("type",CCInteger:create(type))
    ret:putParam("color",CCInteger:create(color))
    ret:send()
end
function ReqSmeltGoodsUnlockCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    require("game.workShop.AlchemyHouseController").getInstance():unlockSuccess(tbl)
    return true
end

--熔炼材料进行制造
--[[ 
    * @p|type|int|模板品类
    * @p|multiple|int|消耗的倍数
    * @p|hideItemId|String|隐藏低品质属性消耗的道具id，没有该字段时，表示没有填入该道具
 ]]
local ReqMakeSmeltGoodsCmd = class("ReqMakeSmeltGoodsCmd",LuaCommandBase)
function ReqMakeSmeltGoodsCmd.req(type,multiple,count,hideItemId,hideItemNum)
    local ret = ReqMakeSmeltGoodsCmd.new()    
    ret:initWithName("smeltGoods.smelt")
    ret:putParam("type",CCInteger:create(type)) --必要参数
    ret:putParam("multiple",CCInteger:create(multiple)) --必要参数
    if count ~= nil then
        ret:putParam("count",CCInteger:create(count))
    end
    if hideItemId and hideItemId ~= "" then
        ret:putParam("hideItemId",CCString:create(hideItemId))
        ret:putParam("hideItemNum",CCInteger:create(1))--默认消耗1个
    end
    ret:send()
end
function ReqMakeSmeltGoodsCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    require("game.workShop.AlchemyHouseController").getInstance():outPutGoodsSuccess(tbl,params)
    return true
end

--提升熟练度
local ImproveModelExpCmd = class("ImproveModelExpCmd",LuaCommandBase)
function ImproveModelExpCmd.req(type,color,uuid,count)
    local ret = ImproveModelExpCmd.new()    
    ret:initWithName("smeltGoods.useItem")
    ret:putParam("uuid",CCString:create(uuid))
    ret:putParam("type",CCInteger:create(type))
    ret:putParam("color",CCInteger:create(color))
    ret:putParam("count",CCInteger:create(count))
    ret:send()
end
function ImproveModelExpCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    require("game.workShop.AlchemyHouseController").getInstance():upgradeModelFunBack(tbl,params)
    return true
end
--------------------------COMMAND------------------------------------

--打开界面请求数据
function AlchemyHouseCommands:reqBaseData()
    GetAlchemyHouseDataCmd.req()
end
--解锁模版
function AlchemyHouseCommands:reqUnlockModel(type,color)
    ReqSmeltGoodsUnlockCmd.req(type,color)
end
--熔炼材料进行制造
function AlchemyHouseCommands:reqMakeGoodsByParams(type,multiple,count,hideItemId)
    ReqMakeSmeltGoodsCmd.req(type,multiple,count,hideItemId)  
end

--提升熟练度
function AlchemyHouseCommands:reqImproveModelExp(type,color,uuid,count)
    ImproveModelExpCmd.req(type,color,uuid,count)
end
return AlchemyHouseCommands