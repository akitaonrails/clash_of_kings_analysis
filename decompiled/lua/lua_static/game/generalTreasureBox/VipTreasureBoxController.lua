--------------------------- 拉取初始信息 Start ---------------------------
VipTreasureBoxCmd = class("VipTreasureBox", LuaCommandBase)
-- 	"vip.box.turntable.ui"
-- (utf_string) deplete:抽奖道具id
-- (utf_string) deplete_num:抽奖道具消耗数量
-- (utf_string) itemidlist:抽到物品的位置
-- (bool) free: 是否用了第一次免费抽奖
function VipTreasureBoxCmd.create(vip)
	dump("vip.box.turntable.ui")
	local ret = VipTreasureBoxCmd.new()
	ret:initWithName("vip.box.turntable.ui")
	ret:putParam("vip", CCInteger:create(vip))
	-- ret:putParam("params", CCString:create(itemId))
	return ret
end

function VipTreasureBoxCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "vip.box.turntable.ui" then
		return false
	end

	dump("VipTreasureBoxCmd:handleReceive")

	local params = dict:objectForKey("params")
	if nil == params then
		dump("ActivityPopupCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	dump(tbl)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("VipTreasureBoxCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end

	-- copy param to VipTreasureBoxController.curReward
	-- box_vip_list = {
 --        "free"       = "0"
 --        "itemidlist" = "1,9,4,"
 --        "stepNum"    = "0"
 --        "table_info" = {
--     		"cond_rate"   = "50"
--     		"condition"   = "1;0"
--     		"deplete"     = "210923"
--     		"deplete_num" = "2;4;8;16;32;64;128;256;512;1024;2048"
--     		"id"          = "290000"
--     		"item"        = "209861;209631;209680;209639;200414;200416;200604;210104;210377;210374;210376;210375"
--     		"item_num"    = "1;1;1;1;1;1;1;1;1;1;1;1;1"
--     		"notice_item" = "1;3;5"
--     		"rate"        = "120;110;100;90;80;70;60;50;40;30;20;10;5"
--     		"vip"         = "8"
-- }
 --    }

	local rewardData = tbl.box_vip_list[1]
	if rewardData.free == "0" then
		rewardData.free = true
	else
		rewardData.free = false
	end
	callItSelfCallFunc(GlobalData, "setVipBoxFree", rewardData.free)
	-- "show_list" = {
 --        1 = {
 --            "itemid"  = "200207"
 --            "itemnum" = "1"
 --            "name"    = "cccc"
 --        }
 --        2 = {
 --            "itemid"  = "200216"
 --            "itemnum" = "1"
 --            "name"    = "cccc"
 --        }
 --        3 = {
 --            "itemid"  = "200236"
 --            "itemnum" = "1"
 --            "name"    = "cccc"
 --        }
 --    }

	local deplete_numList = string.split(rewardData.table_info.deplete_num, ";")
	local itemList = string.split(rewardData.table_info.item, ";")
	local item_numList = string.split(rewardData.table_info.item_num, ";")
	-- 首次免费，所以添加一个0
	table.insert(deplete_numList, 1, "0")

	local vipData = {}
	-- 组装奖励列表
	vipData.rewardDataList = {}
	for key, itemId in pairs(itemList) do
		local tmpTbl = {}
		tmpTbl.deplete_num = tonumber(deplete_numList[key])
		tmpTbl.id = itemId
		tmpTbl.num = item_numList[key]
		vipData.rewardDataList[key] = tmpTbl
	end

	local gotList = string.split(rewardData.itemidlist, ",")

	-- 服务器传的参数带为“1,9,4,",所以需要检测下,
	-- 另服务器传送数据是从0开始的，需注意
	for key, index in pairs(gotList) do
		local num = tonumber(index)
		if num then
			vipData.rewardDataList[num+1].hasGot = true
		else
			gotList[key] = nil
			break
		end
	end
	vipData.deplete = rewardData.table_info.deplete
	vipData.stepStartNum = rewardData.stepNum
	-- 已获取列表
	vipData.gotList = gotList
	vipData.free = rewardData.free
	vipData.addingTime = tonumber(tbl.addingTime)
	vipData.vip = tonumber(rewardData.table_info.vip)
	vipData.vip_now_level = tonumber(tbl.vip_now_level)

	VipTreasureBoxController.box_vip_list = vipData
	VipTreasureBoxController.rewardRecordList = tbl.show_list


	CCSafeNotificationCenter:postNotification("getVipTreasureBoxInfo")
	return true
end
--------------------------- 拉取初始信息 End ---------------------------

--------------------------- 抽奖信息 Start ---------------------------
VipTreasureUseItemCmd = class("VipTreasureUseItem", LuaCommandBase)
function VipTreasureUseItemCmd.create()
	local ret = VipTreasureUseItemCmd.new()
	ret:initWithName("vip.box.turntable.reward")
	dump("vip.box.turntable.reward Ended ")
	return ret
end

function VipTreasureUseItemCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "vip.box.turntable.reward" then
		return false
	end

	dump("VipTreasureUseItemCmd:handleReceive")

	local params = dict:objectForKey("params")
	if nil == params then
		dump("vip.box.turntable.reward no params...")
		return true
	end

	if nil ~= params:objectForKey("errorCode") then
		dump("vip.box.turntable.reward errorCode...")
		return true
	end

	MyPrint("get ok!")
	-- VipTreasureBoxController.params = params

	params = tolua.cast(params, "CCDictionary")
	-- VipTreasureBoxController.dict = dict
	local tbl = dictToLuaTable(params)
	dump(tbl)
-- tbl = {
--     "addingTime" = "1473397533"
--     "index"      = "7"
--     "infoDic" = {
--     }
--     "item"       = "210104"
--     "num"        = "1"
--     "show_list" = {
--     }
-- }

	VipTreasureBoxController.thisRewardIndex = tonumber(tbl.index) + 1
	if tbl.show_list.itemid then
		VipTreasureBoxController.rewardRecordList[#VipTreasureBoxController.rewardRecordList + 1] = tbl.show_list
	end
	local box_vip_list = VipTreasureBoxController.box_vip_list
	box_vip_list.rewardDataList[VipTreasureBoxController.thisRewardIndex].hasGot = true
	box_vip_list.gotList[#box_vip_list.gotList + 1] = tbl.index
	box_vip_list.addingTime = tonumber(tbl.addingTime)
	box_vip_list.free = false

	callItSelfCallFunc(GlobalData, "setVipBoxFree", false)
	VipTreasureBoxController.gotRewardId = tbl.item
	VipTreasureBoxController.gotRewardNum = tbl.num
	CCSafeNotificationCenter:postNotification("getVipTreasureBoxReward")

	return true
end
--------------------------- 抽奖信息 End ---------------------------

VipTreasureBoxController = VipTreasureBoxController or {}
VipTreasureBoxController.box_vip_list = nil
VipTreasureBoxController.curRewardItemId = 0
VipTreasureBoxController.curMessageRet = nil
VipTreasureBoxController.thisRewardIndex = 0
VipTreasureBoxController.gotRewardId = ""
VipTreasureBoxController.gotRewardNum = ""


function VipTreasureBoxController.initReward(vip)
	MyPrint("VipTreasureBoxController initReward , vip: " .. tostring(vip))
	if VipTreasureBoxController.curRewardItemId == 0 then
---------------------------------------------请求页面信息命令-----------------------------------------------------
	    local cmd = VipTreasureBoxCmd.create(vip)
		cmd:send()
---------------------------------------------请求页面信息命令-----------------------------------------------------
		return
	end

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("getVipTreasureBoxInfo"), "1")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
end

function VipTreasureBoxController.getReawrdData()
	return VipTreasureBoxController.box_vip_list
end

function VipTreasureBoxController.getCurTurnItemIndex()
	return VipTreasureBoxController.thisRewardIndex
end

function VipTreasureBoxController.showRewardTip()
	if VipTreasureBoxController.gotRewardId ~= "" 
		and VipTreasureBoxController.gotRewardNum ~= ""
		then

		local array = CCArray:create()
		local arrdic = CCDictionary:create()
		local value = CCDictionary:create()
		value:setObject(CCString:create(VipTreasureBoxController.gotRewardId), "id")
		value:setObject(CCString:create(VipTreasureBoxController.gotRewardNum), "num")
		arrdic:setObject(CCString:create("7"), "type")
		value = tolua.cast(value, "cc.Ref")
        arrdic:setObject(value, "value")
        arrdic = tolua.cast(arrdic, "cc.Ref")
        array:addObject(arrdic)

        -- local dic1 = CCDictionary:create()
        -- dic1:setObject(array, "1")
        -- dic1:setObject(CCBool:create(false), "2")
        -- PortActController:comFunc("flyReward",dic1)
        callItSelfCallFunc(PortActController, "flyReward", array, false)

        
        dic1 = CCDictionary:create()
        dic1:setObject(array, "1")
        local rwdstr = LuaController:comFunc("retReward", dic1)
	end
end

function VipTreasureBoxController:getRewardRecordList()
	return VipTreasureBoxController.rewardRecordList
end

return VipTreasureBoxController




