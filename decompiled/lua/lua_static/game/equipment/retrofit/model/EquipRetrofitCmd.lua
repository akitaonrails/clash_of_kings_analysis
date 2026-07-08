-- @Author: yanwei
-- @Date: 2022-01-05 11:25:46
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-05 11:25:46
-- 装备改造 消息
local EquipRetrofitCmd = class('EquipRetrofitCmd')

function EquipRetrofitCmd:ctor()
    self.control = EquipRetrofitController:getInstance()
end

function EquipRetrofitCmd:reqTest()
    utils.requestServer('nightPet.test', {{"num",CCInteger:create(1)}, {'actId', CCString:create(1)}}, nil, function ( tbl )
        local model = self.control:getRetrofitModel()
        -- gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
	end )
end

--[[
equipment.retrofit	锻造特殊改造

	入参:
    	uuid		String		子装备UUID
    	equipId		String		锻造ID
    	material	String      黑曜石道具id
     
    返参:
     	success		boolean		改造是否成功
     	equip		SFSObject	登陆下发equip Object
]]
function EquipRetrofitCmd:reqRetrofit(uuid, equipId, material)
    local params = {
        {"uuid",CCString:create(uuid)},
        {'equipId', CCString:create(equipId)},
        {"material", CCString:create(material)}
    }
    utils.requestServer('equipment.retrofit', params, nil, function ( tbl, param )
        tbl.uuid = uuid
        local model = self.control:getRetrofitModel()
        model:parseRetrofit(tbl, param)
        gNotifierCenter:trigger(Events.EquipRetrofitOnRetrofit, tbl)
	end )
end

--[[
    equipment.upgrade.attribute 	锻造特殊改造————升级属性槽

    入参:
    	uuid 		String		装备UUID
    	index		int			属性槽index(从0开始)

    返参:
    	equip 		SFSObject	登陆下发equip Object
]]
function EquipRetrofitCmd:reqUpgradeAttribute(uuid, index)
    local params = {
        {"uuid",CCString:create(uuid)},
        {'index', CCInteger:create(index)},
    }
    utils.requestServer('equipment.upgrade.attribute', params, nil, function ( tbl, param )
        local model = self.control:getRetrofitModel()
        model:parseUpgradeAttribute(tbl, param)
        gNotifierCenter:trigger(Events.EquipRetrofitOnUpgradeAttribute, tbl)
	end )
end

--[[
    equipment.attribute.change	锻造特殊改造————属性槽更改属性

	入参:
    	uuid 		String  	装备UUID
    	effectId 	String		效果号对应ID
     	index		int			属性槽index(从0开始)

    返参:
    	equip		Object		登陆下发equip Object
]]
function EquipRetrofitCmd:reqAttributeChange(uuid, effectId, index)
    local params = {
        {"uuid",CCString:create(uuid)},
        {"effectId",CCString:create(effectId)},
        {'index', CCInteger:create(index)},
    }
    utils.requestServer('equipment.attribute.change', params, nil, function ( tbl, param )
        local model = self.control:getRetrofitModel()
        model:parseAttributeChange(tbl, param)
        gNotifierCenter:trigger(Events.EquipRetrofitOnAttributeChange, tbl)
	end )
end

--[[
    equipment.retrofit.suit.change	锻造特殊改造————镶嵌套装宝石

    入参:
    	uuid 		String 		装备UUID
     	itemId 		String 		镶嵌宝石ID
     	index 		int 		套装槽索引(从0开始)

    返参:
     	success 	boolean		改造是否成功
    	equip 		SFSObject 	登陆下发equip Object
]]
function EquipRetrofitCmd:reqSuitChange(uuid, itemId, index)
    local params = {
        {"uuid",CCString:create(uuid)},
        {"itemId",CCString:create(itemId)},
        {'index', CCInteger:create(index)},
    }
    utils.requestServer('equipment.retrofit.suit.change', params, nil, function ( tbl, param )
        local model = self.control:getRetrofitModel()
        model:parseSuitChange(tbl, param)
        gNotifierCenter:trigger(Events.EquipRetrofitOnSuitChange, tbl)
	end )
end

return EquipRetrofitCmd