-- 古迹破碎掉落材料箱控制类
local FactionFallMaterialBoxCtr = class("FactionFallMaterialBoxCtr")

local  FestivalActGiftBoxInstance = nil

local FestivalActGiftBoxInstance = FestivalActGiftBoxInstance or nil
function FactionFallMaterialBoxCtr.getInstance()
	if FestivalActGiftBoxInstance == nil then
		FestivalActGiftBoxInstance = FactionFallMaterialBoxCtr.new()
	end
	return FestivalActGiftBoxInstance
end

FactionFallMaterialBoxCtr.RestoreType = {
    Stone_Per               = 1,
    Stone_Num               = 2,
    Medicament              = 3,
}

local FactionFallMaterialBoxCmd = class('FactionFallMaterialBoxCmd', LuaCommandBase)
function FactionFallMaterialBoxCmd.create(index, marchType)
    local ret = FactionFallMaterialBoxCmd.new()
    ret:initWithName('world.march')
    ret:putParam('point', CCInteger:create(atoi(index)))
    ret:putParam('type', CCInteger:create(atoi(marchType)))

    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    ret:putParam('marchKey', CCString:create(md5Key))
    ret:send()
end

function FactionFallMaterialBoxCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)   
    if type(tbl) == 'boolean' then
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
        return tbl
    end

    return true
end

---获得地图上mapviewmapview
function FactionFallMaterialBoxCtr:popMapFallMaterialBoxUnderPopView(cityIndex)
	local data = {}
	data.cityIndex = cityIndex
	data.matchType = MarchMethodType.CLASH_CIVILIZATION_GAIN_FALL
	data.controller = self:getInstance()

	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face2")
	local view  = Drequire("game.NewWorld.fallMaterial.FactionFallMaterialBoxPopView"):create(data) 
	PopupViewController:addPopupView(view)
end

-- 获取掉落材料信息
function FactionFallMaterialBoxCtr:getFallMaterialCfgById(id)
    local config = CCCommonUtilsForLua:getGroupByKey("clash_civilization_fall_material")
	return config[id]
end

function FactionFallMaterialBoxCtr:refreshFallMaterial(tbl)
	if tbl.expired == "1" then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52660546"), 3, 0, true)
		return
	end
	if tbl.disappear == "1" then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52660538"), 3, 0, true)
		return
	end
	if tbl.score then
		CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
		local str = getLang("52660535",tbl.score)
		local m_ctrl = require("game.NewWorld.FactionController").getInstance()
		local name = m_ctrl:getNameByIndex(tonumber(tbl.clashIndex)) or ""
		if tbl.addMax == "1" then
			str = string.format("%s\n%s",str, getLang("52660537",name))
		else
			if tbl.recoverDefence then
				str = string.format("%s\n%s",str, getLang("52660536",name,tbl.recoverDefence))
			end
		end
		CCCommonUtilsForLua:call("flyHint", "", "", str, 3, 0, true)
	end
	if tbl.potion then
		local itemId = tbl.itemId or ""
		local m_ctrl =  require("game.NewWorld.fallMaterial.FactionFallMaterialBoxCtr").getInstance()
		local cfgData = m_ctrl:getFallMaterialCfgById(itemId)
		local name = cfgData and getLang(cfgData.name) or ""
		local str = getLang("105111",name,"+"..tbl.potion)
		CCCommonUtilsForLua:call("flyHint", "", "", str, 3, 0, true)
		CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
	end
end

function FactionFallMaterialBoxCtr:reqMaterialBoxCmd(index, marchType)
    FactionFallMaterialBoxCmd.create(index, marchType)
end

function FactionFallMaterialBoxCtr:checkFallMaterialGet(clashIndex)
	local fCtrl = require("game.NewWorld.FactionController").getInstance()
    local data = fCtrl:getClashData()
    if table.isNilOrEmpty(data) then
        return false
    end
    local curClashData = data[tonumber(clashIndex)]
    local faction = curClashData and curClashData.faction or ""
    local curInfo = fCtrl:getFactionKingdomInfoData()
    if not curInfo then
        return false
    end
    local kingdomInfo = curInfo.kingdomInfo
    local leaderKingdom = kingdomInfo.leaderKingdom
    if curInfo.fightRebel == "1" then
        leaderKingdom = kingdomInfo.serverId
    end
    local state = leaderKingdom ~= faction 
    return state
end
	
return FactionFallMaterialBoxCtr