---------------------------------------------------------------------------------------------
-- 模块 : COK - 装扮
-- 描述 : 附魔功能 查询
---------------------------------------------------------------------------------------------
local FuMoNewQuery = class("FuMoNewQuery")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function FuMoNewQuery:ctor()
    self.mgrIns = FuMoNewMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- checkOpen -- 查询是否开启
---------------------------------------------------------------------------------------------
function FuMoNewQuery:checkOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('dress_attribute_new')
end
---------------------------------------------------------------------------------------------
-- getCostItem -- 获取附魔道具id
---------------------------------------------------------------------------------------------
function FuMoNewQuery:getCostItem()
    return 213782
end
---------------------------------------------------------------------------------------------
-- getBufDialogList -- 获取附魔效果描述列表
---------------------------------------------------------------------------------------------
function FuMoNewQuery:getBufDialogList(cur_level)
    local bufList = {}
	local data = {}
    local xmlData = luaXmlController:getGroupByKey('luaxml_dress_attribute_new')
	for k,v in pairs(xmlData) do
		if not cur_level or atoi(v.level) <= cur_level then
            local dialogTbl = string.splitNSep(v.skill_dialog, '|;')
            for _,dialog in ipairs(dialogTbl) do
			    -- bufList[#bufList + 1] = {
                --     dialog = dialog,
                --     xmlData = v
                -- }
				if data[dialog[1]] then
					data[dialog[1]].value = data[dialog[1]].value + atoi(dialog[2])
				else
					data[dialog[1]] = {
						id = dialog[1],
						value = atoi(dialog[2]),
						xmlData = v
					}
				end
            end
		end
	end
	for _,v in pairs(data) do
		table.insert(bufList, v)
	end
	table.sort( bufList, function ( a,b )
		return atoi(a.xmlData.level) > atoi(b.xmlData.level)
	end )
	return bufList
end
---------------------------------------------------------------------------------------------
-- getCurLevel -- 获取当前等级
---------------------------------------------------------------------------------------------
function FuMoNewQuery:getCurLevel()
    return self.mgrIns:getFuMoNewModel():getAvatarLevel()
end
---------------------------------------------------------------------------------------------
-- getCurExp -- 获取当前经验
---------------------------------------------------------------------------------------------
function FuMoNewQuery:getCurExp()
    return self.mgrIns:getFuMoNewModel():getAvatarMaxExp()
end
---------------------------------------------------------------------------------------------
-- getBufList -- 获取附魔效果列表
---------------------------------------------------------------------------------------------
function FuMoNewQuery:getBufList()
    local bufList = {}
    local xmlData = luaXmlController:getGroupByKey('luaxml_dress_attribute_new')
	for k,v in pairs(xmlData) do
		bufList[#bufList + 1] = clone(v)
	end
	table.sort( bufList, function ( a,b )
		return atoi(a.level) < atoi(b.level)
	end )
	return bufList
end
---------------------------------------------------------------------------------------------
-- getNextBuff -- 获取下级效果
---------------------------------------------------------------------------------------------
function FuMoNewQuery:getNextBuff(curLv)
	local xmlData = {}	
	local data = luaXmlController:getGroupByKey('luaxml_dress_attribute_new')
	for k,v in pairs(data) do
		if v.skill_dialog then
			xmlData[#xmlData + 1] = {exp=v.exp, level=v.level, skill_dialog=v.skill_dialog}
		end
	end
	table.sort( xmlData, function ( a,b )
		if a and b then
			local numberA = tonumber(a.level) or 0
			local numberB = tonumber(b.level) or 0
			return numberA < numberB
		end
		return false
	end )

	for k,v in pairs(xmlData) do
		if tonumber(v.level) > tonumber(curLv) then
			return v
		end
	end
	return xmlData[#xmlData]
end
---------------------------------------------------------------------------------------------
-- checkShowFumoOne -- 查询是否开启单次附魔
---------------------------------------------------------------------------------------------
function FuMoNewQuery:checkShowFumoOne()
    return CCCommonUtilsForLua:isFunOpenByKey('show_fumo_once_button')
end
return FuMoNewQuery