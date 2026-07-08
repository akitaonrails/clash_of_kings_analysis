-- 背包协议
local OLegendItemCmd = class('OLegendItemCmd')
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

function OLegendItemCmd:ctor()
    self.control = OLegendItemController:getInstance()
end
-- 请求背包数据
function OLegendItemCmd:reqBagData()
    local params = nil
    utils.requestServer('outland.item.list', params, nil, function ( tbl )
        local model = self.control:getItemModle()
        model:parse(tbl.itemList)
        CCSafeNotificationCenter:postNotification("MSG_GET_BAG_DATA")
	end )
end
-- 使用道具
function OLegendItemCmd:useTool(uuid,itemId,count)
    utils.requestServer('outland.item.use',  {{"uuid",CCString:create(uuid)},{"itemId",CCString:create(itemId)},{"num",CCInteger:create(count)}}, nil, function ( tbl )
        local model = self.control:resetTool(tbl)
        if not table.isNilOrEmpty(tbl.reward) then
            createTableFlyReward(tbl.reward)
        end
        if tbl.energy ~= nil then -- 体力更新
            OL_BattleController:updateEnergy(tbl) 
        end
        gNotifierCenter:trigger("USE_TOOL_CALLBACK",tbl)
	end )
end

function OLegendItemCmd:removeEquipment(equipmentType)
    utils.requestServer('outland.unloadEquip',  {{"type",CCInteger:create(equipmentType)}}, nil, function ( tbl )

        gNotifierCenter:trigger("USE_TOOL_CALLBACK",tbl)
	end )
end

-- 请求商店数据
function OLegendItemCmd:reqMallData(point_id)
    utils.requestServer( 'mall.data', {{"mallId", CCString:create(144)},{"pointId",CCString:create(point_id)}}, nil, function ( tbl )
       
        gNotifierCenter:trigger("MSG_GET_SHOP_DATA",tbl)
        
    end)
end

-- 请求购买道具
function OLegendItemCmd:reqMallBuy(exchangeGroupId,targetId, num)
    utils.requestServer( 'mall.buy', {
        {"mallId", CCString:create(144)},
        {"exchangeGroupId", CCString:create(exchangeGroupId)},
        {"configId", CCString:create(targetId)},
        {"num", CCInteger:create(num)},
    }, nil, function ( tbl )

        local item = OLegendItemController:getInstance():getItemModle():getItemById(tbl.goodsObj.itemId)
        if item then
            local content = getLang(item.config.name).."+"..tbl.goodsObj.num
            CCCommonUtilsForLua:call("flyHint", item.config.icon..".png", "", content)
        end
       
        gNotifierCenter:trigger("OLEGEND_BUY_SUCCESS", tbl)
    end)
end

return OLegendItemCmd

