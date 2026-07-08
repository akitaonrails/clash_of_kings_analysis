-- @Author: chenyongda
-- @Date:   2019-11-20 17:08:03
local GoodsJumpMgr = class("GoodsJumpMgr")

-------------------------------------------------------------------------------------------
------------------------------------跳转函数定义---------------------------------------------
-------------------------------------------------------------------------------------------

-- local function GoMainCity()
	-- local currentSceneId = SceneController:call("getCurrentSceneId")

	-- if currentSceneId ~= SCENE_ID_MAIN then
	-- 	WorldController:call("getInstance"):setProperty("beHasWorldBackData", true)
 --        local world = WorldMapView:call("instance")
 --        if world then
 --            world:call("leaveWorld")
 --        else
 --            SceneController:call("gotoScene", SCENE_ID_MAIN)
 --        end
 --    end
-- end

-- local function GoMasterArcherView()
-- 	local mgr = require("game.activity.MasterArcher.MasterArcherMgr").getInstance()
-- 	if mgr:isOpen() and not isCrossServerNow() then
--         local skinname = "MasterArcher_face"
--         if utils.isSpineResReady(skinname) then
--         	PopupViewController:call("removeAllPopupView")
--     		view = Drequire("game.activity.MasterArcher.MasterArcherView"):create(self.m_data)
--         	PopupViewController:addPopupInView(view)
--         else
--             utils.flyHint(string.format("%s not ready",skinname))
--         end
--     else
--     	YesNoDialog:call("show", getLang("168108"))  			--活动尚未开启
-- 	end
-- end

-- local function GoMasterArcherShopView()
-- 	local mgr = require("game.activity.MasterArcher.MasterArcherMgr").getInstance()
-- 	if mgr:isOpen() and not isCrossServerNow() then
--         local skinname = "MasterArcher_face"
--         if utils.isSpineResReady(skinname) then
--         	PopupViewController:call("removeAllPopupView")
        	
-- 			local data = {activityId = mgr:getActId()}
-- 			local view = Drequire("game.activity.MasterArcher.MasterArcherShop"):create(data)
-- 		    PopupViewController:addPopupInView(view)
--         else
--             utils.flyHint(string.format("%s not ready",skinname))
--         end
--     else
--     	YesNoDialog:call("show", getLang("168108"))  			--活动尚未开启
-- 	end
-- end
-------------------------------------------------------------------------------------------
------------------------------------跳转函数表---------------------------------------------
-------------------------------------------------------------------------------------------

local Jump_Func_Map = {
	[7] = {}
}

-- local Jump_Func_Map_2 = {
	-- [1] = {func = GoMasterArcherView} 									--王牌射手主界面
	-- [2] = {func = GoMasterArcherShopView} 								--王牌射手兑换商店
-- }

-------------------------------------------------------------------------------------------
------------------------------------跳转处理主函数-------------------------------------------
-------------------------------------------------------------------------------------------

function GoodsJumpMgr:dealGoodsJump(dict)
	local data = dictToLuaTable(dict)
	local goodsId = data.itemId
	local goType = data.goType
	local goDes = tostring(data.goDes)

	local dealFunc = CCCommonUtilsForLua.jumpToTarget					--通用跳转
	if Jump_Func_Map[goType] and Jump_Func_Map[goType][goDes] then 		--自己定义跳转
		dealFunc = Jump_Func_Map[goType][goDes]
	end

	if dealFunc then
		dealFunc(goType, goDes)
	end
end

return GoodsJumpMgr

