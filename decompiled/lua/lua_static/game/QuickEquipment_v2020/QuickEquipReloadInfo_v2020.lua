--[[
    QuickEquipReloadInfo_v2020
    一键切换 - 切换设置

    报错返回数据格式：
        {
            "errorCode": "E_ONE_KEY_LOAD_CHECK",
            "errorData": {
                "equipId": "e499abd1e1d547f28d40249326bdf9ab",
                "uid": "18008684000646",
                "errorCause": "REPEAT_EQUIP_IDS",
                "heroId": 53502,
                "from": "HERO_EQUIP",
                "errorCauseCode": 0,
                "fromIndex": 2
            },
            "errorMsg": "Unknown Error"
        }
]] 

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020").getInstance()

local QuickEquipReloadInfo_v2020 = class("QuickEquipReloadInfo_v2020", LuaCommandBase)
function QuickEquipReloadInfo_v2020.create(index, externFunc)
    local ret = QuickEquipReloadInfo_v2020.new()
    ret:initWithName("oneKeyLoad.load")
    ret:putParam("index", CCInteger:create(index))
    ret.selectindex = index
    ret.externFunc = externFunc
    return ret
end

function QuickEquipReloadInfo_v2020:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
  
    QuickEquipmentController_v2020.getInstance():retStartReloadInfo(tbl, self.selectindex, self.externFunc)
    if isFunOpenByKey("formation_train") then
		local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
        if FormationTrainCtr then 
            FormationTrainCtr:getInstance():getCmdManager():reqFormationTrainBag()
        end 
		
	end
    return true
end

return QuickEquipReloadInfo_v2020