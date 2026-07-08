--[[ 
    QuickSwitchEquipmentController_v2020
    快速切换装备控制类
 ]]

 local QuickSwitchEquipmentController_v2020 = class("QuickSwitchEquipmentController_v2020")
 local _instance = _instance or nil
 
 local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

 function QuickSwitchEquipmentController_v2020.getInstance()
     if not _instance then 
         _instance = QuickSwitchEquipmentController_v2020.new() 
     end
     return _instance
 end
 
 -- 处理C++调用
 function QuickSwitchEquipmentController_v2020:fireEventRef( key, dict )
     if key == "addLayer" then
         self:addLayer(dict:objectForKey("node"))
     end
 end
 
 function QuickSwitchEquipmentController_v2020:addLayer(node)
     if node then
         local _layer = nil
         if CCCommonUtilsForLua:isFunOpenByKey("QuickSwitchEquipmentLayer_v2021") then
            _layer = Drequire("game.QuickEquipment_v2020.QuickSwitchEquipmentLayer_v2021").create()
            _layer:setPositionX(-23)
         else
            _layer = Drequire("game.QuickEquipment_v2020.QuickSwitchEquipmentLayer_v2020").create()
         end
         node:addChild(_layer)
     end
 end
 
 function QuickSwitchEquipmentController_v2020:getCurIndex()
     return cc.UserDefault:getInstance():getIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), 0)
 end
 
 function QuickSwitchEquipmentController_v2020:getDataByIndex(index)
    local _data = {}
    local _group = QuickEquipmentController_v2020.getInstance():getGroupData(index)
    if _group then
        _data.name = _group.title
    end

    _data.setting = QuickEquipmentController_v2020.getInstance():getSettingList(index)

    return _data
 end
 
 function QuickSwitchEquipmentController_v2020:setIndex(index, data)
    if QuickEquipmentController_v2020.getInstance():isCanChange(index) then
        if nil == data then
            data = self:getDataByIndex(index)
        end
        
        if data == nil or data.setting == nil then
            return
        end

        local function externFunc()
            cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), index)
            cc.UserDefault:getInstance():flush()
            CCSafeNotificationCenter:postNotification("QuickEquipmentMainCell_LastUseIndex", CCInteger:create(index))
        end

        QuickEquipmentController_v2020.getInstance():startReloadInfo(index, externFunc)
    end
 end
 
 return QuickSwitchEquipmentController_v2020