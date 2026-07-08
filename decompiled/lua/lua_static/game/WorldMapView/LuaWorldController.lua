local LuaWorldController = class("LuaWorldController")

function LuaWorldController:fireCommonEvent(newKey, data)
	if newKey == "startPlaceData" then
		-- 切换到世界时的逻辑处理
    	self:startPlaceData()
	elseif newKey == "setPlaceData" then
		-- 携带数据，切换到世界
		local tbl = dictToLuaTable(data)
		self:setPlaceData(tbl)
	elseif newKey == "goTo_Scene_ID_Main" then
		-- 准备切换到内城
		local tbl = dictToLuaTable(data)
		self:goToMainScene(tbl)
	elseif newKey == "doIn_Scene_ID_Main" then
		-- 切换到内城要做的事
		self:doInMainScene()
	elseif newKey == "openTroopInformationView" then
		-- 打开部队详情
		local tbl = dictToLuaTable(data)
		local view = Drequire('game.WorldMapView.TroopInformationView'):create(tbl.marchId, tbl.pointId, tbl.uuid)
		PopupViewController:addPopupView(view)
    end
end

-- 最新世界地图放置逻辑，设置数据，并且在下次增加时进行判定
--[[ 
	data.type  1 放置文明堡垒，2迁移文明堡垒，3放置樱花树，4移动樱花树,
		5、调用9格皮肤迁城逻辑。数据逻辑为(这里采用与服务器协议保持一致):
			nineType:int(皮肤获取方式  0：皮肤切换 1：使用皮肤道具)
  				-- typeParam:string(皮肤参数  皮肤ID or 道具ID)，拆分
  			avatarStatusId 皮肤状态码
  			avatarItemId 道具ID

--]]
function LuaWorldController:setPlaceData(data)
	dump(data, " LuaWorldController:setPlaceData is: ")
	WorldController:call("getInstance"):setProperty("beHasPlaceData", true)

	local point = WorldController:call("getInstance"):getProperty("selfPoint")

	if data.tilePoint then
		point = data.tilePoint
	else
    	data.tilePoint = point
    end
	-- data数据必须包含type和啥还没确定，哈哈
	self.m_placeData = data

	if SceneController:call("getCurrentSceneId") == 11 then
        WorldMapView:call("gotoTilePoint", point)
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
    else
    	WorldController:call("getInstance"):setProperty("addMonsterPoint", -1)
        SceneController:call("gotoScene", 11, false, true, WorldController:call("getIndexByPoint", point))
    end
    PopupViewController:call("forceClearAll", true)
    
end

function LuaWorldController:startPlaceData()
	dump(self.m_placeData, "startPlaceData self.m_placeData is: ")
	if self.m_placeData.type == 1 then
		local function callBack(index)
			CivFortressController:startPlaceCmd(index)
		end
		self.m_placeData.picNode = CivFortressController:getCivFortressFigure()
		self.m_placeData.picNode:setScale(1.4)
		local view = Drequire("game.WorldMapView.WorldPlaceItemView"):create(self.m_placeData, callBack)
		PopupViewController:addPopupView(view)
	elseif self.m_placeData.type == 2 then
		local function callBack(index)
			CivFortressController:startPlaceMoveCmd(index)
		end
		self.m_placeData.picNode = CivFortressController:getCivFortressFigure()
		self.m_placeData.picNode:setScale(1.4)
		local view = Drequire("game.WorldMapView.WorldPlaceItemView"):create(self.m_placeData, callBack)
		PopupViewController:addPopupView(view)
	elseif self.m_placeData.type == 3 then
		local function callBack(index)
			SakuraTreeController:startPlaceCmd(index)
		end
		self.m_placeData.picNode = SakuraTreeController:getSakuraTreeNode()
		self.m_placeData.gridNum = 1
		self.m_placeData.picNode:setScale(1.4)
		local view = Drequire("game.WorldMapView.WorldPlaceItemView"):create(self.m_placeData, callBack)
		PopupViewController:addPopupView(view)
	elseif self.m_placeData.type == 4 then
		local function callBack(index)
			SakuraTreeController:startMoveCmd(index)
		end
		self.m_placeData.picNode = SakuraTreeController:getSakuraTreeNode()
		self.m_placeData.gridNum = 1
		self.m_placeData.picNode:setScale(1.4)
		local view = Drequire("game.WorldMapView.WorldPlaceItemView"):create(self.m_placeData, callBack)
		PopupViewController:addPopupView(view)

	elseif self.m_placeData.type == 5 then
		-- 调用地块切换逻辑
		local newTbl = {}
		newTbl.nineType = tostring(self.m_placeData.nineType)
		newTbl.avatarStatusId = self.m_placeData.avatarStatusId
		newTbl.avatarItemId = self.m_placeData.avatarItemId
        local dict = luaToDict(newTbl)
        dict:setObject(CCString:create("MoveCityPopUpView"), "name")
        LuaController:call("openPopViewInLua", dict)
     elseif self.m_placeData.type == 6 then

     	--放置移动
     	local data = {}
     	data.callBack = self.m_placeData.callBack

     	data.picNode = tolua.cast(self.m_placeData.picNode,"cc.Node")

     	data.picNode:setScale(1.4)
        data.gridNum = 1
     	--self.m_placeData.picNode:release()

     	local view = Drequire("game.WorldMapView.WorldPlaceItemView"):create(data, data.callBack)
		PopupViewController:addPopupView(view)

	 elseif self.m_placeData.type == 7 then
		-- 开仓放粮-放置粮仓
		local OpenGranaryController = require("game.OpenGranary.OpenGranaryController") -- 开仓放粮
		local function callBack(index)
			OpenGranaryController:startPlaceCmd(index)
		end
		self.m_placeData.picNode = OpenGranaryController:getGranaryFigure()
		self.m_placeData.picNode:setScale(1.4)
		local view = Drequire("game.WorldMapView.WorldPlaceItemView"):create(self.m_placeData, callBack)
		PopupViewController:addPopupView(view)
    elseif self.m_placeData.type == 8 then
        -- 砍价王-放置
        local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
        local function callBack(index)
            BargainKingController:startPlaceCmd(index)
        end
        self.m_placeData.picNode = BargainKingController:getBargainKingFigure()
        self.m_placeData.picNode:setScale(1.4)
        local view = Drequire("game.WorldMapView.WorldPlaceItemView"):create(self.m_placeData, callBack)
        PopupViewController:addPopupView(view)
	 end
    
	self.m_placeData = nil
end

function LuaWorldController:goToMainScene(data)
	dump(data, " LuaWorldController:goToMainScene is: ")
	-- data数据必须包含type和啥还没确定，哈哈
	self.m_mainSceneData = data
	local currentSceneId = SceneController:call("getCurrentSceneId")

	if currentSceneId ~= SCENE_ID_MAIN then
		WorldController:call("getInstance"):setProperty("beHasWorldBackData", true)
        local world = WorldMapView:call("instance")
        if world then
            world:call("leaveWorld")
        else
            SceneController:call("gotoScene", SCENE_ID_MAIN)
        end
    else
		-- 就在内城直接响应
    	self:doInMainScene()
    end    
end

function LuaWorldController:doInMainScene()
	if self.m_mainSceneData == nil then
		return
	end
	if self.m_mainSceneData.type == 1 then
		-- 切换到内城，弹出皮肤装扮
		PopupViewController:call("removeAllPopupView")
		local scene = ImperialScene:call("getInstance")
		if nil ~= scene then
			local function openAvatar()
				dump("openAvatar runOnce")
				-- CCCommonUtilsForLua.jumpToTarget(1, FUN_BUILD_MAIN)
				scene:call("setUnMoveScence", false)
				scene:call("onMoveToBuildAndOpen", 400000000, 7)
			end
			scene:runAction(utils.getDelayAction(0.35, openAvatar))
		end

        local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
		local view = AvatarViewEx.create()
		-- 2019-10-16 hyp 跳转到装扮界面，增加可选参数（PAGE_TYPE），控制切换标签，默认切换到商城标签（和原来一样）
		-- PAGE_STORE = 0 跳转到装扮时切换到商城标签, PAGE_WARDROBE = 1 跳转到装扮时切换到装扮标签
		if self.m_mainSceneData["PAGE_TYPE"] == "PAGE_WARDROBE" then
			view:changeToWardrobe()
		end
		PopupViewController:call("addPopupInView", view)
	end
	self.m_mainSceneData = nil
end


return LuaWorldController
