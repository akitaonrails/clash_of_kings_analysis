require("initLib")

GeneralTreasureBoxMaxBatchOpenCount = GeneralTreasureBoxMaxBatchOpenCount or 0
--------------------------- 切换类型信息 Start ---------------------------
local GenTreasureBoxTypeCmd = class("GenTreasureBoxTypeCmd", LuaCommandBase)
function GenTreasureBoxTypeCmd.create(newType, callBack)
	local ret = GenTreasureBoxTypeCmd.new()
	ret:initWithName("get.table.value")
	ret:putParam("type", CCInteger:create(2))
	ret:putParam("params", CCString:create(newType))

	ret._callBack = callBack
	return ret
end

function GenTreasureBoxTypeCmd:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end

	return true
end
--------------------------- 切换类型信息 End ---------------------------
--------------------------- 拉取初始信息 Start ---------------------------
local GenTreasureBoxCmd = class("GenTreasureBox", LuaCommandBase)
-- 	"get.table.value"
-- @t|请求table信息
--      @r|type|int|请求的表格类型 1为box_ordinary
--      @r|params|String|自定义参数 类型1的自定义为物品id
--      @p|type|int|数据
--      @p|params|int|自定义参数

--      params 中包含 
--      reward_info表的reward信息
--      baodi_num保底次数
--      baodi_reward保底的id        
--      key_item钥匙
function GenTreasureBoxCmd.create(itemId)
	local ret = GenTreasureBoxCmd.new()
	ret:initWithName("get.table.value")
	-- ret:putParam("version", CCString:create("0.1"))
	ret:putParam("type", CCInteger:create(1))
	ret:putParam("params", CCString:create(itemId))
	return ret
end

function GenTreasureBoxCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "get.table.value" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		return true
	end

	--dump("ActivityPopupCmd:handleReceive - " .. params)
	-- copy param to GenTreasureBoxController.curReward 
	local tbl = dictToLuaTable(params)
	GenTreasureBoxController.curRewardData = tbl.params.reward_info
	GenTreasureBoxController.curRewardItemId = tbl.params.itemId
	GenTreasureBoxController.baodi_num = tonumber(tbl.params.baodi_num)
	GenTreasureBoxController.special = tonumber(tbl.params.special)
	GenTreasureBoxController.needGold = tonumber(tbl.params.para5)
	if tbl.params.baodi_reward then
		GenTreasureBoxController.baodi_rewardId = tbl.params.baodi_reward[1].value.id
	end

	CCSafeNotificationCenter:postNotification("getGenTreasureBoxReward")

	return true
end
--------------------------- 拉取初始信息 End ---------------------------

--------------------------- 抽奖信息 Start ---------------------------
GenTreasureUseItemCmd = class("GenTreasureUseItem", LuaCommandBase)
function GenTreasureUseItemCmd.create(itemId,itemNum)
	if itemNum == nil then 
		itemNum = 1
	end		
	local info = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", tonumber(itemId))
	local uuid = info:comFunc("getUuid", 0):getCString()

	local ret = GenTreasureUseItemCmd.new()
	ret:initWithName("item.use")
	ret:putParam("num", CCInteger:create(itemNum))
	ret:putParam("uuid", CCString:create(uuid))
	return ret
end

function GenTreasureUseItemCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "item.use" then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end

	params = tolua.cast(params, "CCDictionary")
	-- GenTreasureBoxController.dict = dict
	local tbl = dictToLuaTable(params)
	-- dump(tbl,"GenTreasureUseItemCmd data+++",10)
	
	-- if nil ~= params:objectForKey("errorCode") then
	-- 	dump("GenTreasureUseItemCmd.create errorCode...")
	-- 	return true
	-- end
	if tbl.errorCode and tbl.errorCode ~= "" then
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end

	MyPrint("get ok!")
	-- GenTreasureBoxController.params = params
	GenTreasureBoxController.curMessageRet = tbl
	GenTreasureBoxController.reqItemId = tbl["itemId"]

	-- 设置当前的项
	GenTreasureBoxController.thisRewardIndex = GenTreasureBoxController.resetThisRewardId()

	MyPrint("addTool begin!")
	local itemId = params:valueForKey("itemId"):intValue()
    local count = params:valueForKey("count"):intValue()
    callItSelfCallFunc(ToolController, "addTool", tonumber(itemId), tonumber(count))
	MyPrint("addTool end!")

	CCSafeNotificationCenter:postNotification("msg_refreash_tool_data")
	GenTreasureBoxController.resetReward()
	CCSafeNotificationCenter:postNotification("msg_back_treasure_box_use_item")

	--callItSelfCallFunc(ToolController, "useTool", tonumber("210507"), 1, false, false)
	CCSafeNotificationCenter:postNotification("msg.tool.change")

	return true
end
--------------------------- 抽奖信息 End ---------------------------

GenTreasureBoxController = GenTreasureBoxController or {}
GenTreasureBoxController.curRewardData = nil
GenTreasureBoxController.curRewardItemId = 0
GenTreasureBoxController.curMessageRet = nil
GenTreasureBoxController.state = 0
GenTreasureBoxController.thisRewardIndex = 0
GenTreasureBoxController.baodi_num = 10
GenTreasureBoxController.baodi_rewardId = nil


function GenTreasureBoxController.setMaxBatchOpenCount(count)
	GeneralTreasureBoxMaxBatchOpenCount=count
end

function GenTreasureBoxController.getMaxBatchOpenCount()
	return GeneralTreasureBoxMaxBatchOpenCount
end

function GenTreasureBoxController.setBoxType(boxType)
	local str = "false"
	if boxType == 2 then
		str = "true"
	end

	local cmd = GenTreasureBoxTypeCmd.create(str)
	cmd:send()
end

function GenTreasureBoxController.initReward(itemId)
	MyPrint("initReward , cur: " .. tostring(GenTreasureBoxController.curRewardItemId) .. ", itemId : " .. tostring(itemId))
	if GenTreasureBoxController.curRewardItemId == 0 or
		GenTreasureBoxController.curRewardItemId ~= tonumber(itemId) then
	    local cmd = GenTreasureBoxCmd.create(itemId)
		cmd:send()
		GenTreasureBoxController.state = 1
		return
	end

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("getGenTreasureBoxReward"), "1")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
end

function GenTreasureBoxController.getReawrdData()
	return GenTreasureBoxController.curRewardData
end

function GenTreasureBoxController.getCurTurnItemIndex()
	return GenTreasureBoxController.thisRewardIndex
end

function GenTreasureBoxController.resetReward()
	GenTreasureBoxController.curRewardData = GenTreasureBoxController.curMessageRet.itemEffectObj.reward_info
	GenTreasureBoxController.curRewardItemId = tonumber(GenTreasureBoxController.curMessageRet.itemId)
	GenTreasureBoxController.baodi_num = tonumber(GenTreasureBoxController.curMessageRet.itemEffectObj.baodi_num)
	GenTreasureBoxController.special = tonumber(GenTreasureBoxController.curMessageRet.itemEffectObj.special)
	if GenTreasureBoxController.curMessageRet.itemEffectObj.baodi_reward then
		GenTreasureBoxController.baodi_rewardId = GenTreasureBoxController.curMessageRet.itemEffectObj.baodi_reward[1].value.itemId
	end
end

function GenTreasureBoxController.resetThisRewardId()

					-- (utf_string) c: item.use
					-- (sfs_object) p: 
					-- 	(int) count: 95
					-- 	(utf_string) itemId: 210507
					-- 	(sfs_object) itemEffectObj: 
					-- 		(sfs_array) reward_info: 
					-- 			(sfs_object)
					-- 				(utf_string) id: 209861
					-- 				(utf_string) num: 4
					
-- return message 
					-- 		(sfs_array) reward: 
					-- 			(sfs_object)
					-- 				(int) type: 7
					-- 				(sfs_object) value: 
					-- 					(utf_string) itemId: 209631
					-- 					(utf_string) para2: 10
					-- 					(long) vanishTime: 0
					-- 					(utf_string) para1: 163
					-- 					(int) rewardAdd: 4
					-- 					(int) count: 4
					-- 					(utf_string) uuid: 6311dbe9423d4ab69e3f87a4b6c0c2ca

	local tmp = GenTreasureBoxController.curMessageRet.itemEffectObj.reward[1].value
	local cur_t = GenTreasureBoxController.getReawrdData()

	for i = 1, #cur_t do
		if cur_t[i].id == tmp.itemId and cur_t[i].num == tmp.rewardAdd then
			MyPrint("resetReward = " .. i)
			return i
		end
	end

	MyPrint("resetReward = error ")
	return 0

end

function GenTreasureBoxController.canLottery(itemId)
	local itemInfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", tonumber(itemId))
	local itemNum = itemInfo:comFunc("getCNT", 0):getValue()
	if itemNum <= 0 then 
		return false
	end

  	local keyid = tonumber(CCCommonUtilsForLua:getPropById(itemId, "para4"))
  	if keyid <= 0 then
  		return true
  	end

	local keyInfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", keyid)
	local keyNum = keyInfo:comFunc("getCNT", 0):getValue()
	if keyNum <= 0 then
		return false
	end

	return true
end

function GenTreasureBoxController.getItemCount(itemId)
	local itemInfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", tonumber(itemId))
	local itemNum = itemInfo:comFunc("getCNT", 0):getValue()

  	local keyid = tonumber(CCCommonUtilsForLua:getPropById(itemId, "para4"))
  	if keyid <= 0 then
  		return itemNum, 0
  	end

	local keyInfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", keyid)
	local keyNum = keyInfo:comFunc("getCNT", 0):getValue()

	return itemNum, keyNum, keyid
end

local ShowRewardTip_Dialog = 1 --直接使用弹框显示结果
function GenTreasureBoxController.showRewardTip(tipType)
	if not GenTreasureBoxController.curMessageRet then 
		return
	end
	
	local tdata = GenTreasureBoxController.curMessageRet.itemEffectObj
	-- dump(tdata,"itemEffectObj+++",10)

	if nil ~= tdata["reward"] then
        local awardTable = tdata["reward"]
		if #awardTable == 0 then 
			return 
		end

        -- dump(awardTable,"reward+++",10)
        local array = CCArray:create()
        for k,v in pairs(tdata["reward"]) do
            local arrdic = CCDictionary:create()
            local value = CCDictionary:create()
            local valueTable = awardTable[tonumber(k)]["value"]
            for k,v in pairs(valueTable) do
                value:setObject(CCString:create(tostring(v)), tostring(k))
            end
            arrdic:setObject(CCString:create("7"), "type")
            value = tolua.cast(value, "cc.Ref")
            arrdic:setObject(value, "value")
            arrdic = tolua.cast(arrdic, "cc.Ref")
            array:addObject(arrdic)
        end

		if tdata["baodi_reward"] ~= nil then 
			for k, v in pairs(tdata["baodi_reward"]) do
				-- dump(k,"in pairs+++")
	            local arrdic = CCDictionary:create()
	            local value = CCDictionary:create()
	            local valueTable = tdata["baodi_reward"][tonumber(k)]["value"]
	            for k,v in pairs(valueTable) do
	            	-- dump(v,"value+++",10)
	                value:setObject(CCString:create(tostring(v)), tostring(k))
	            end
	            arrdic:setObject(CCString:create("7"), "type")
	            value = tolua.cast(value, "cc.Ref")
	            arrdic:setObject(value, "value")
	            arrdic = tolua.cast(arrdic, "cc.Ref")
	            array:addObject(arrdic)
	        end
		end

	    if tdata.gold then
	    	GlobalDataCtr.setPlayerGold(tdata.gold, true)
	    end

        -- PortActController:getInstance():flyReward(array,false)
        -- local rwdstr = LuaController:retReward(array)
        -- CCSafeNotificationCenter:sharedNotificationCenter():postNotification("msg.fastcarry.reward.end")

    	if tipType == ShowRewardTip_Dialog then

			if tdata["baodi_reward"] ~= nil then 
				for k, v in pairs(tdata["baodi_reward"]) do
					table.insert(tdata["reward"],1,v)
		        end
			end

			local itemid = GenTreasureBoxController.reqItemId
			local dicItemEff = luaToDict(tdata)
			local dic = CCDictionary:create()
			dic:setObject(CCString:create(itemid),"itemId")
			dic:setObject(dicItemEff,"itemEffectObj")
			dic:setObject(CCString:create("1"),"ignoreItemCount") --不修改道具数量
			dic:setObject(CCString:create("1"),"doNotMerge")	  --不使用数量合并
			dic:setObject(CCString:create("1"),"useRewardAddForCount")
			ToolController:call("retUseTool", dic) 
		else
			local dic1 = CCDictionary:create()
	        dic1:setObject(array, "1")
	        dic1:setObject(CCBool:create(false), "2")
	        PortActController:comFunc("flyReward",dic1)
		end

        local dic1 = CCDictionary:create()
        dic1:setObject(array, "1")
        local rwdstr = LuaController:comFunc("retReward", dic1)
    end
end

return GenTreasureBoxController




