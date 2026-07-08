-- @Author:fenghaibin 
-- @Date: 2020-07-15
-- @Description: 神秘宝箱控制类
local MysteryBoxController = class("MysteryBoxController")

local _instance = nil
function MysteryBoxController.getInstance()
    if _instance == nil then
        _instance = MysteryBoxController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function MysteryBoxController:ShowDetailView(itemId)
    local view = Drequire("game.MysteryBox.MysteryBoxRwdListView"):create({["itemId"]=itemId})
    if view then
        PopupViewController:addPopupView(view)
    end
end

function MysteryBoxController:OpenUseItemView(itemData)
    local itemId = itemData.itemId
    local maxNumStr = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId) , "max_usenum")
    local maxNum = string.isNilOrEmpty(maxNumStr) and 50 or atoi(maxNumStr)
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if toolInfo then
        local curNum = toolInfo:call("getCNT")
        maxNum = maxNum < curNum and maxNum or curNum
    end

    local viewClass = Drequire("game.CommonPopup.ToolNumSelectView")
    local selectView = viewClass:create(itemId, atoi(maxNum), 0, ToolType.MysteryBox)
    PopupViewController:addPopupView(selectView)
end

-- 神秘宝箱特殊使用处理
function MysteryBoxController:reqUseItemData(itemId, num)
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if toolInfo and toolInfo:getProperty("type")==87 then
        local uuid = toolInfo:getProperty("uuid")
        utils.requestServer( 'item.use', 
        {{"uuid",CCString:create(uuid)}, {"num",CCInteger:create(num)}}, nil, 
        function ( tbl )
            local showTbl = {}
            local rwdTbl = {}
            local function tryInsertRwdTbl(v, group_index_sort)
                if not table.isNilOrEmpty(v) then
                    -- table.insert(rwdTbl, v)
                    -- 合并下goods奖励
                    local rewardType = tonumber(v.type)
                    if rewardType == RewardTypeConfig.R_GOODS then
                        local findRwd = table.find(rwdTbl, function(cur)
                            return cur.value and cur.value.itemId == v.value.itemId
                        end)
                        if table.isNilOrEmpty(findRwd) then
                            table.insert(rwdTbl, v)
                        else
                            findRwd.value.rewardAdd = tostring(atoi(findRwd.value.rewardAdd) + atoi(v.value.rewardAdd))
                            if atoi(findRwd.value.count) < atoi(v.value.count) then
                                findRwd.value.count = v.value.count
                            end
                        end
                    else
                        table.insert(rwdTbl, v)
                    end

                    local temp_v = self:parseRwdData(v)
                    temp_v.group_index_sort = group_index_sort
                    local findTbl = table.find(showTbl, function(cur)
                        return cur.itemId == temp_v.itemId
                    end)
                    if table.isNilOrEmpty(findTbl) then
                        table.insert(showTbl, temp_v)
                    else
                        findTbl.num = tostring(atoi(findTbl.num) + atoi(temp_v.num))
                    end
                end
            end 

            for _,v in ipairs(tbl.commonRewardArray) do
                tryInsertRwdTbl(v, 0)
            end
            for _,rwdArr in ipairs(tbl.extraRewardArrayArray) do
                for _,v in ipairs(rwdArr) do
                    tryInsertRwdTbl(v, 1)
                end
            end

            table.sort(showTbl, function(a, b)
                if a.group_index_sort == b.group_index_sort then
                    return atoi(a.num) < atoi(b.num)
                else
                    return a.group_index_sort > b.group_index_sort
                end
            end)
            local view = Drequire("game.MysteryBox.MysteryBoxChestView"):create(showTbl, rwdTbl)
            if view then
                PopupViewController:addPopupView(view)
            end
            local _dict = CCDictionary:create()
            _dict:setObject(CCString:create(tbl.itemId), "itemId")
            _dict:setObject(CCString:create(tostring(tbl.count)), "count")
            -- ToolController:call("retUseTool", _dict)
            -- 神秘宝箱数量刷新逻辑从C整理到lua,便于修改
            toolInfo:call("setLastUseTime", getTimeStamp())
            toolInfo:call("setCNT", atoi(tbl.count))
            CCSafeNotificationCenter:postNotification(MSG_TOOL_CHANGE, CCInteger:create(tbl.itemId))
            CCSafeNotificationCenter:postNotification("msg.use.tool", _dict)
            CCSafeNotificationCenter:postNotification(MSG_REFREASH_TOOL_DATA, CCInteger:create(tbl.itemId))
        end )
    end
end

function MysteryBoxController:parseRwdData(reward)
    local newTbl = {}
	newTbl.type = 0
    newTbl.isBling = reward.isBling
    newTbl.blingScale = reward.blingScale
	local rewardType = tonumber(reward.type)
	if rewardType == RewardTypeConfig.R_GOODS then
        newTbl.itemId = reward.value.id or reward.value.itemId
        newTbl.num = reward.value.num or reward.value.rewardAdd
    elseif rewardType == RewardTypeConfig.R_EQUIP then
        newTbl.itemId = reward.value.id or reward.value.itemId
        newTbl.num = reward.value.num or reward.value.rewardAdd
		newTbl.type = 1
	elseif rewardType == RewardTypeConfig.R_DRAGON_SKILL_ID then
		newTbl.itemId = reward.value.id or reward.value.itemId
        newTbl.num = reward.value.num or reward.value.rewardAdd
		newTbl.type = 2
	elseif rewardType == RewardTypeConfig.R_EQUIPMENT_GEM then
		newTbl.itemId = reward.value.id or reward.value.itemId
		newTbl.num = reward.value.num or reward.value.rewardAdd
		newTbl.level = reward.value.level or 1
		newTbl.type = 3
    else
		newTbl.itemId = reward.value.id or reward.value.itemId
		newTbl.num = reward.value.num or reward.value.rewardAdd
    end
    newTbl.hideBoxShow = reward.hideBoxShow
    return newTbl
end

return MysteryBoxController