local LongJingCtl = class("LongJingCtl")

function LongJingCtl:ctor()
end

-- 获取新龙晶2023充能配置
function LongJingCtl:getDgNewLevelConfig()
    if self.dgnewLevelConfigs then
        return self.dgnewLevelConfigs
    end
    self.dgnewLevelConfigs = {}
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("dgnew_level")
    for k,v in pairs(_xmlData or {}) do
        local keyStr = v.dg_id .. "_" .. v.dg_type
        if not self.dgnewLevelConfigs[keyStr] then
            self.dgnewLevelConfigs[keyStr] = {}
        end
        self.dgnewLevelConfigs[keyStr][v.dg_level] = v
    end
    return self.dgnewLevelConfigs
end 

function LongJingCtl:getDgNewCfgByParams(dgId, dgType, level)
    if not self.dgnewLevelConfigs then
        self.dgnewLevelConfigs = self:getDgNewLevelConfig()
    end
    local keyStr = dgId .. "_" .. dgType
    if self.dgnewLevelConfigs[keyStr] then
        local lv = tostring(level)
        return self.dgnewLevelConfigs[keyStr][lv] 
    end
    return {}
end 

-- 获取属性数据 0全部 1基础 3高级 2预留对应的随机类型
function LongJingCtl:getDgNewAttr(m_itemId, attrType, m_longjingInfo)
    local leftPropList = {}
	local rightPropList = {}

    local minnVes = self:getDgNewValuesVec(m_itemId, 0)
    local maxnVes = self:getDgNewValuesVec(m_itemId, self:getDgNewCfgBaseMaxLevel())
    local showDiasVec = m_longjingInfo:getProperty("showDias")
	local valuesVec = m_longjingInfo:getProperty("values")
    local extraCount = m_longjingInfo:getProperty("extraCount")

    local m_leftPropLv = m_longjingInfo:call("getbasePropLv")
    local m_rightPropLv = m_longjingInfo:call("getrandomPropLv")
    -- 基本属性
    local levelCfg = self:getDgNewCfgByParams(m_itemId, '0', m_leftPropLv)
    local pfVec = string.split(levelCfg.effect_value_type, "|")
    local pmVec = string.split(levelCfg.dg_effect, "|")
    -- 高级属性
    local levelCfgAdvanced =  self:getDgNewCfgByParams(m_itemId, '1', m_rightPropLv)
	local para_advanced = levelCfgAdvanced.effect_value_type 
    local effectpm_advanced = levelCfgAdvanced.dg_effect
    local extPVec = string.len(para_advanced) > 0 and string.split(para_advanced, "|") or {}
    local extPmVec = string.len(effectpm_advanced) > 0 and string.split(effectpm_advanced, "|") or {}

	for i=1, #showDiasVec do 
		local baseValue = tonumber(valuesVec[i]) --minnVes[i]
        local chargeValue = m_longjingInfo:call("addLongjingChargeEffect",i)
		if i <= extraCount or extraCount == -1 then -- 基础属性
			local listObj = {} 
			listObj.pf = pfVec[i] == "1" and "" or "%"
            listObj.pm = CCCommonUtilsForLua:call("getEffPM", pmVec[i])
			listObj.desc = showDiasVec[i]
            -- infoview
            -- local chargeValue = nVec[i]-minnVes[i]
            listObj.num = tostring(string.format("%.2f",baseValue))
            listObj.addNum = tonumber(string.format("%.2f",chargeValue))
            listObj.longjingId = m_itemId
            listObj.extraCount = extraCount
            -- chargeview
            listObj.curNum = tonumber(string.format("%.2f",chargeValue))
            listObj.maxNum = tonumber(maxnVes[i]-minnVes[i])
			listObj.type = 1
			leftPropList[#leftPropList+1] = listObj
		else -- 高级属性
			local eIdx = i-extraCount
			local listObj = {}
			listObj.pf = extPVec[eIdx] == "1" and "" or "%"
			listObj.pm = CCCommonUtilsForLua:call("getEffPM", extPmVec[eIdx])
			listObj.desc = showDiasVec[i]
			-- infoview
            -- local chargeValue = extNVec[eIdx]-minnVes[i]
            listObj.num = tostring(string.format("%.2f",baseValue))
            listObj.addNum = tonumber(string.format("%.2f",chargeValue))
            listObj.longjingId = m_itemId
            listObj.extraCount = extraCount
            -- chargeview
            listObj.curNum = tonumber(string.format("%.2f",chargeValue))
            listObj.maxNum = tonumber(maxnVes[i]-minnVes[i])
			listObj.type = 2 
			rightPropList[#rightPropList+1] = listObj
		end
	end
    if attrType == 0 then
        local m_propList = {}
        table.append(m_propList, leftPropList)
        table.append(m_propList, rightPropList)
        return m_propList
    elseif attrType == 1 then
        return leftPropList
    elseif attrType == 3 then
        return rightPropList
    end
    return {}
end 

-- 获取新龙晶2023充能最大等级基本
function LongJingCtl:getDgNewCfgBaseMaxLevel()
    if self.baseMax then
        return self.baseMax
    end
    local baseMax = GlobalData:call("shared"):getProperty("longjing2023BaseMaxLv")
    self.baseMax = baseMax == 0 and 100 or baseMax
    return self.baseMax
end 

-- 获取新龙晶2023充能最大等级高级
function LongJingCtl:getDgNewCfgAdvanceMaxLevel()
    if self.advancedMax then
        return self.advancedMax
    end
    local advancedMax = GlobalData:call("shared"):getProperty("longjing2023AdvanceMaxLv")
    self.advancedMax = advancedMax == 0 and 100 or advancedMax
    return self.advancedMax
end 

-- 获取新龙晶2023属性值
function LongJingCtl:getDgNewValuesVec(dgId, level)
    local function getValues(dgId, level, attrType)
        local keyStr = dgId.."|"..tostring(level).."|"..tostring(attrType)
        local dgValue = CCCommonUtilsForLua:call("getParamByGroupAndKey", "dgnew_level", "dgid_level_type", keyStr, "dg_value")
        local nVec = string.len(dgValue) > 0 and string.split(dgValue, "|") or {}
        return nVec
    end 

    local nVecs = {}
    table.append(nVecs, getValues(dgId, level, 0))
    table.append(nVecs, getValues(dgId, level, 1))
    return nVecs
end 

-- 获取新龙晶2023消耗item
function LongJingCtl:getDgNewCostItem(dgId, level, attrType)
    local keyStr = dgId.."|"..tostring(level).."|"..tostring(attrType)
    local dgItem = CCCommonUtilsForLua:call("getParamByGroupAndKey", "dgnew_level", "dgid_level_type", keyStr, "dg_item")
    if string.isNilOrEmpty(dgItem) == false then 
        local costVec = string.len(dgItem) > 0 and string.split(dgItem, "|") or {}
        if #costVec > 0 then
            return costVec[1]
        end
    end
    return nil
end 

return LongJingCtl
