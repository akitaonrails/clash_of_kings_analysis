--[[ 
    快速切换装备控制类
    2019.8.23   Awen
 ]]

local QuickSwitchEquipmentController = class("QuickSwitchEquipmentController")
local _instance = _instance or nil

function QuickSwitchEquipmentController.getInstance()
    if not _instance then 
        _instance = QuickSwitchEquipmentController.new() 
    end
    return _instance
end

-- 处理C++调用
function QuickSwitchEquipmentController:fireEventRef( key, dict )
	Dprint('QuickSwitchEquipmentController:fireEvenntRef key='..key)
	if key == "addLayer" then
        self:addLayer(dict:objectForKey("node"))
	end
end

function QuickSwitchEquipmentController:addLayer(node)
    Dprint('QuickSwitchEquipmentController:addLayer', node)
    if node then
        local _layer = Drequire("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentLayer").create()
        node:addChild(_layer)
    end
end

function QuickSwitchEquipmentController:getCurIndex()
    return cc.UserDefault:getInstance():getIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), 0)
end

function QuickSwitchEquipmentController:getDataByIndex(index)
    Dprint('QuickSwitchEquipmentController:getDataByIndex', index)
    local _data = {}
    local _group = QuickEquipmentController.getInstance():getGroupData(index)
    if _group then
        _data.name = _group.title
    end

    local _setting = QuickEquipmentController.getInstance():getSettingList(index)
    for _,v in pairs(_setting or {}) do
        if v~=nil and v.id == SettingListPlayerId then
            _data.setting = v
            break
        end
    end

    return _data
end

function QuickSwitchEquipmentController:setIndex(index, data)
    dump(data, 'QuickSwitchEquipmentController:setIndex '..index..' '..tostring(QuickEquipmentController.getInstance():isCanChange(index)))
    if QuickEquipmentController.getInstance():isCanChange(index) then
        if nil == data then
            data = self:getDataByIndex(index)
        end
        
        if data == nil or data.setting == nil then
            return
        end

        local dragonInMarch = false
        local arrayInMarch = false
        local dragonId = data.setting.dragonConfigId ~= "0" and data.setting.dragonConfigId or nil
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", dragonId)
        -- 若有龙正在出征时
        if dragonInfo then
            dragonInMarch = dragonInfo:call("getInMarch")
            if dragonInMarch then dragonId = nil end
        end

        local arrayId = data.setting.aormationId ~= "0" and data.setting.aormationId or nil
        if arrayId then
            local arrayState = TacticalDepController.getInstance().TacticalActData[tostring(arrayId)].state
            if arrayState == 2 then    -- 出征队伍正在使用阵法
                arrayInMarch = true
                arrayId = nil
            end
        end

        if dragonInMarch or arrayInMarch then
            local function confirmFunc()
                local function externFunc()
                    if not dragonInMarch and dragonInfo then
                        DragonController:call("changeActiveDragon", dragonInfo:call("getUuid"))
                    end
    
                    cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), index)
                    cc.UserDefault:getInstance():flush()
                    CCSafeNotificationCenter:postNotification("QuickEquipmentMainCell_LastUseIndex",CCInteger:create(index))        
                end
                -- QuickEquipmentController.getInstance():startReloadInfo(index, dragonId, arrayId)
                -- 该部分协议和changeActiveDragon切换驻守龙的方法同时使用会有显示bug，目前龙和阵法的字段暂时都不传，切换守城的龙和阵法完全由前端走别的控制方法
                QuickEquipmentController.getInstance():startReloadInfo(index, nil, nil, externFunc)
            end

            local function noFunc()
                PopupViewController:call("removeLastPopupView")
            end    
            
            local view = YesNoDialog:show(getLang(""), confirmFunc, 0, false, noFunc)
            YesNoDialog:showCancelButton(view)       
        else
            local function externFunc()
                if dragonInfo then
                    DragonController:call("changeActiveDragon", dragonInfo:call("getUuid"))
                end
                cc.UserDefault:getInstance():setIntegerForKey("QuickEquipmentMainCell_LastUseIndex" .. utils.getSelfUid(), index)
                cc.UserDefault:getInstance():flush()
                CCSafeNotificationCenter:postNotification("QuickEquipmentMainCell_LastUseIndex",CCInteger:create(index))
            end
            QuickEquipmentController.getInstance():startReloadInfo(index, nil, nil, externFunc)  -- 后两个字段暂时为空，原因同上
        end
    end
end

return QuickSwitchEquipmentController