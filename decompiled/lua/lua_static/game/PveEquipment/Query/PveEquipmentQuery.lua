---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 :  PVE装备背包查询类  
---------------------------------------------------------------------------------------------
local PveEquipmentQuery = class("PveEquipmentQuery")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:ctor()
    self.pveEquipMgr = PveEquipmentMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- checkPveEquipOpen -- 检查pve装备系统是否开启    
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:checkPveEquipOpen()
    return true
end
---------------------------------------------------------------------------------------------
-- getCurBagData -- 获取当前背包装备数据    
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getCurBagData()
    local bagData = self.pveEquipMgr:getEquipModel():getBagData()
    return bagData or {}
end
---------------------------------------------------------------------------------------------
-- getCurWearEquipData -- 获取当前装备中的数据    
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getCurWearEquipData()
    local wearEquipData = self.pveEquipMgr:getEquipModel():getWearEquipmentData()
    return wearEquipData or {}
end
---------------------------------------------------------------------------------------------
-- getEquipInfoByUid -- 获取背包内装备信息通过uid
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getEquipInfoByUid(uid)
    local equipData = self:getCurBagData()
    local info = table.find(equipData, function(cur)
        return cur.uid == uid
    end)
    return info
end
---------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------
-- getEquipInfoByUuid -- 获取背包内装备信息通过Uuid
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getEquipInfoByUuid(Uuid)
    local equipData = self:getCurBagData()
    local info = table.find(equipData, function(cur)
        return cur.uuid == Uuid
    end)
    return info
end
---------------------------------------------------------------------------------------------
-- getWearEquipByType -- 通过类型获取当前装备中对应的装备
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getWearEquipByType(equipType)
    local equipData = self:getCurWearEquipData()
    local info, idx = table.find(equipData, function(cur)
        return cur._xmlData.type == tostring(equipType)
    end)
    return info, idx
end
---------------------------------------------------------------------------------------------
-- checkEquipWearingByUuid -- 通过uuid检查是否装备中
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:checkEquipWearingByUuid(uuid)
    local equipData = self:getCurWearEquipData()
    local info = table.find(equipData, function(cur)
        return cur.uuid == uuid
    end)
    return not not info
end
---------------------------------------------------------------------------------------------
-- getXmlEuipDataById -- 通过id获取本地表中的配置
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getXmlEuipDataById(id)
    local groupXmlData = luaXmlController:getGroupByKey('luaxml_pve_equipment')
    return groupXmlData[tostring(id)]
end
---------------------------------------------------------------------------------------------
-- getAttributeName -- 获取属性名称
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getAttributeName(attribute_id)
    local attributeXmlData = luaXmlController:getGroupByKey('luaxml_pve_attribute')
    local info = table.find(attributeXmlData, function(cur)
        return cur.attribute_id == attribute_id
    end)
    return info and info.name or ""
end
---------------------------------------------------------------------------------------------
-- getAttributeInfo -- 获取属性Info
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getAttributeInfo(attribute_id)
    local attributeXmlData = luaXmlController:getGroupByKey('luaxml_pve_attribute')
    local info = table.find(attributeXmlData, function(cur)
        return cur.attribute_id == attribute_id
    end)
    return info
end
---------------------------------------------------------------------------------------------
-- getBaseAttributeDes -- 获取基础属性描述
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getBaseAttributeDes(equipId)
    local strDes = getLang('52630281') .. '\n'
    local quipData = self:getXmlEuipDataById(equipId)
    if quipData then
        local attriTbl = string.splitNSep(quipData.basic_attribute,"|;")
        for _,v in ipairs(attriTbl) do
            local attriName = getLang(self:getAttributeName(v[1]))
            local attriNum = v[2]
            strDes = string.join('', strDes, attriName, ' +', attriNum, '%', '\n')
        end
    end
    return strDes
end
---------------------------------------------------------------------------------------------
-- getSpeAttributeDes -- 获取特殊属性描述
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getSpeAttributeDes(extraProperty, dialogId)
    local strDes = '\n' .. getLang('52630285')
    if not string.isNilOrEmpty(dialogId) then
        strDes = '\n' .. getLang(dialogId)
    end
    local attriTbl = string.splitNSep(extraProperty,"|;")
    if not table.isNilOrEmpty(attriTbl) then
        for k,v in ipairs(attriTbl) do
            local attriName = getLang(self:getAttributeName(v[1]))
            local attriNum = v[2]
            if string.isNilOrEmpty(attriNum) then
                strDes = string.join('', strDes, '\n', attriName)
            else
                strDes = string.join('', strDes, '\n', attriName, ' +', attriNum, '%')
            end
            
        end
    else
        strDes =  string.join('', strDes, '\n', getLang('52630292'))
    end
    return strDes
end
---------------------------------------------------------------------------------------------
-- getLimitNum -- 获取背包最大值
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getLimitNum()
    return self.pveEquipMgr:getEquipModel():getLimitNum()
end
function PveEquipmentQuery:getLockLimitNum()
    return self.pveEquipMgr:getEquipModel():getLockLimitNum()
end
---------------------------------------------------------------------------------------------
-- checkReachedMaximum -- 检查是否到达背包上限
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:checkReachedMaximum()
    local bagData = self:getCurBagData()
    local maxNum = self:getLimitNum()
    local curNum = sizen(bagData)
    return curNum >= maxNum
end
---------------------------------------------------------------------------------------------
-- checkEquipInBagByType -- 通过类型检测背包内是否有对应道具
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:checkEquipInBagByType(equipType)
    local bagData = self:getCurBagData()
    local info = table.find(bagData, function(cur)
        return cur._xmlData.type == tostring(equipType)
    end)
    return not not info
end
---------------------------------------------------------------------------------------------
-- getSelectDeleteColor -- 获取快捷删除选择颜色
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getSelectDeleteColor()
    return self.pveEquipMgr:getEquipModel():getCurSelectDelColor()
end
---------------------------------------------------------------------------------------------
-- getSelectTxtByColor -- 获取选择颜色label
-- 52630034=选择装备
-- 52630035=白色品质
-- 52630036=绿色
-- 52630037=蓝色
-- 52630038=紫色
-- 52630039=橙色
-- 52630040=金色
-- 52630041=及以下品质
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getSelectTxtByColor(color, touch_label)
    if color == 1 then
        local label = CCLabelIF:call("create1", getLang('52630035'))
        label:call("setFontSize", 18)
        label:call("setColor", cc.c3b(147,147,147))
        if touch_label then
            touch_label:setString(getLang('52630035'))
            local width = touch_label:getContentSize().width + 5
            return label, width
        else
            return label
        end
    else
        local tmpTxt = string.join('', "<s 18><c 939393ff>", getLang('52630041'))
        local txtTbl = {'52630036','52630037','52630038','52630039','52630040'}
        local txtColorTbl = {
            "<s 18><c 43c132ff>",
            "<s 18><c 14bdf5ff>",
            "<s 18><c 8230dfff>",
            "<s 18><c ff6000ff>",
            "<s 18><c f7ff22ff>",
        }
        local colorIdx = color - 1
        local txt = string.join('',txtColorTbl[colorIdx], getLang(txtTbl[colorIdx]), tmpTxt)
        if touch_label then
            touch_label:setString(getLang(txtTbl[colorIdx]) .. getLang('52630041'))
            local richLabelWidth = touch_label:getContentSize().width + 5
            local contentLabel = IFHyperlinkText:call("create", txt, cc.size(richLabelWidth, 0), false, false)
            contentLabel:setAnchorPoint(ccp(0, 1))
            return contentLabel,richLabelWidth
        else
            local contentLabel = IFHyperlinkText:call("create", txt, cc.size(135, 0), false, false)
            contentLabel:setAnchorPoint(ccp(0, 1))
            return contentLabel
        end
    end
end

-- getEquipNumById -- 获取背包内装备信息通过configId
---------------------------------------------------------------------------------------------
function PveEquipmentQuery:getEquipNumById(configId, isFree)
    local equipData = self:getCurBagData()
    local curNum = 0
    for k, v in ipairs(equipData) do
        if v.configId == configId then
            if isFree then
                if v.on == "0" and v.lock == "0" then
                    curNum = curNum + 1
                end
            else
                curNum = curNum + 1
            end
        end
    end
    return curNum
end
---------------------------------------------------------------------------------------------

return PveEquipmentQuery
