local VipStoreController = {}
--------------------------- 拉取初始信息 Start ---------------------------
local SVIP_SHOP_ACTIVE = "svipShop.active"
local activeSvipShip = class("activeSvipShip", LuaCommandBase)
function activeSvipShip.create()
	local ret = activeSvipShip.new()
	ret:initWithName(SVIP_SHOP_ACTIVE)
	return ret
end

function activeSvipShip:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		-- 解析失败
		CCSafeNotificationCenter:call("postNotification", RetGetSellItemMsg, CCBool:create(false))
		return tbl
	end
	-- 激活成功，设置状态
	dump(tbl, "activeSvipShip:handleReceive")
	VipStoreController.setStoreData(tbl)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.SVIPLevel = playerInfo:setProperty("SVIPLevel")
    local needPoint = tonumber(CCCommonUtilsForLua:getPropById("99033", "k1")) or 10000
    local SVIPPoint = playerInfo:getProperty("SVIPPoint")
    playerInfo:setProperty("SVIPPoint", SVIPPoint - needPoint)
    playerInfo:setProperty("svipShop_level", 1)
    -- 设置vip经验

	ToolController:startGetSellItems()
	return true
end
--------------------------- 拉取初始信息 End ---------------------------

-- -- --------------------------- 购买信息 Start ---------------------------
-- local ActivityBankBuyCmd = class("ActivityBankBuyCmd", LuaCommandBase)
-- function ActivityBankBuyCmd.create(id)
-- 	local ret = ActivityBankBuyCmd.new()
-- 	ret:initWithName("invest.add")
-- 	ret:putParam("id", CCString:create(tostring(id)))
-- 	return ret
-- end

-- function ActivityBankBuyCmd:handleReceive(dict)
-- 	local tbl = self:parseMsg(dict)
-- 	if type(tbl) == "boolean" then
-- 		return tbl
-- 	end
-- 	VipStoreController.getBuyDataCallBack(tbl)

-- 	return true
-- end
-- ------------------------- 购买信息 End ---------------------------

-- ----------------------------- 领取信息 Start ---------------------------
-- local ActivityBankRewardCmd = class("ActivityBankRewardCmd", LuaCommandBase)
-- function ActivityBankRewardCmd.create(pos)
-- 	local ret = ActivityBankRewardCmd.new()
-- 	ret:initWithName("invest.receive")
-- 	ret:putParam("pos", CCInteger:create(pos))
-- 	return ret
-- end

-- function ActivityBankRewardCmd:handleReceive(dict)
-- 	local tbl = self:parseMsg(dict)
-- 	if type(tbl) == "boolean" then
-- 		dump(" parseMsg result is: "..tostring(tbl))
-- 		return tbl
-- 	end
-- 	VipStoreController.getRewardDataCallBack(tbl)
-- 	return true
-- end
-- ------------------------- 领取信息 End ---------------------------

function VipStoreController.activeSvipShip()
	local cmd = activeSvipShip.create()
	cmd:send()
end

function VipStoreController.setStoreData(data)
	VipStoreController.storeData = data
end

function VipStoreController.getShopData()
	if not VipStoreController.shopData then
	    local shopData = CCCommonUtilsForLua:getGroupByKey("svip_shop_building")
	    VipStoreController.shopData = {}
	    for key, data in pairs(shopData) do
	        local level = tonumber(data.level)
	        local tbl = {
	            level = level,
	            exp = tonumber(data.exp),
	            next_exp = tonumber(data.next_exp),
	        }
	        VipStoreController.shopData[level] = tbl
	    end
	end
	return VipStoreController.shopData
end

function VipStoreController.getSvipStoreExp()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local svipShop_exp = playerInfo:getProperty("svipShop_exp")
    local svipShop_level = playerInfo:getProperty("svipShop_level")

	local shopData = VipStoreController.getShopData()
	if svipShop_level > #shopData then
		svipShop_level = #shopData
		playerInfo:setProperty("svipShop_level", svipShop_level)
	end
	if svipShop_level > 1 then
		svipShop_exp = svipShop_exp - shopData[svipShop_level - 1].next_exp
	end
	local nextLevelExp = 0
	if svipShop_level > 0 then
		nextLevelExp = shopData[svipShop_level].exp
	end

	return svipShop_exp, nextLevelExp
end

function VipStoreController.setSvipStoreExp(addExp)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local svipShop_exp = playerInfo:getProperty("svipShop_exp")

    local shopData = VipStoreController.getShopData()
    local svipShop_level = playerInfo:getProperty("svipShop_level")
    local newExp = svipShop_exp + addExp
    playerInfo:setProperty("svipShop_exp", newExp)

    local levelChanged = false
    -- 如果没达到等级上限，且经验超过最大值则显示等级+1
    while svipShop_level < #shopData and newExp >= shopData[svipShop_level].next_exp do
		svipShop_level = svipShop_level + 1
		playerInfo:setProperty("svipShop_level", svipShop_level)
		levelChanged = true
    end

    -- 弹出 SVIP 商店升级界面
    if levelChanged then
        local view = Drequire("game.Vip.VipStoreUpgradeView"):create(svipShop_level)
        PopupViewController:addPopupView(view)
    end

    return levelChanged
end

return VipStoreController






