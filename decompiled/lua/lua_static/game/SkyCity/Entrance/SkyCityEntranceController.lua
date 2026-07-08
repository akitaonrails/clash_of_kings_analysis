--[[********************************************************************************************
 ***                                  COK - 天空家园                                          ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        入口 管理器                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local SkyCityEntranceController = class("SkyCityEntranceController")

--[[********************************************************************************************
 * IsOpen -- 入口开关是否打开                                                                     *
 *                                                                                             *
 *=============================================================================================]]
 function SkyCityEntranceController:IsOpen()
    return not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("sky_city_v2")
 end

--[[********************************************************************************************
 * Enter -- 进入 天空家园                                                                        *
 *                                                                                             *
 *=============================================================================================]]
-- function SkyCityEntranceController:Enter()
--     local serverType = PlayerInfoController:getServerType()
--     if serverType == ServerType.SERVER_SKY_CITY or serverType == ServerType.SERVER_SKY_CITY_TEST then 
--         return 
--     end
--     self:reqEnter()
-- end

--[[********************************************************************************************
 * Exit -- 退出 天空家园 服，回到game服                                                            *
 *                                                                                             *
 *=============================================================================================]]
-- function SkyCityEntranceController:Exit()
--     if serverType == ServerType.SERVER_SKY_CITY or serverType == ServerType.SERVER_SKY_CITY_TEST then 
--         self:reqExit()
--     end
-- end

-- function SkyCityEntranceController:getTileMapFileName()
--     CCLoadSprite:call("loadDynamicResourceByName", "skycity_mapother_face")
--     return "SkyCityMap.tmx"
-- end


--[[********************************************************************************************
 * to_do_action -- c++层，调用lua统一行为接口                                                     *
 *                                                                                             *
 *=============================================================================================]]
-- function SkyCityEntranceController:to_do_action(dict)
--     local action = dict:objectForKey("action"):getCString()
   
--     --初始化主ui
-- 	if action == 'init_skycity_gameui_node' then
--         local parent =  dict:objectForKey("parent")
--         tolua.cast(parent, "cc.Node")

--         local view = Drequire("game.SkyCity.MainUI.GameMain"):create(parent:getContentSize())
--         parent:addChild(view)
--     end

--     --获取地图文件名
--     if action == 'getTileMapFileName' then 
--         dict:setObject(CCString:create(self:getTileMapFileName()), "tileMapFileName")
--     end

--     --更新地图上的坐标
--     if action == 'updateMapDisplayPoint' then 
--         local x = dict:objectForKey("x")
-- 	    x = tolua.cast(x, "CCInteger")
--         x = x:getValue()
--         local y = dict:objectForKey("y")
-- 	    y = tolua.cast(y, "CCInteger")
--         y = y:getValue()
--         if self.playerInfo == nil then 
--             self.playerInfo = {}
--         end
--         self.playerInfo.curX = x
--         self.playerInfo.curY = y
--         gNotifierCenter:trigger("updateMainUIPos", x, y)
--     end

--     --获取内城渲染节点
--     if action == 'ceaterInnerLayer' then 
--         local innerc = require("game.SkyCity.InnerCity.SkyInnerCityController").getInstance()
--         dict:setObject(innerc:createInnerLayer(), "inner")
--     end
-- end

function SkyCityEntranceController:InitSkyCityData( dict )
    local tmp = dictToLuaTable(dict)
	dump(tmp, "skyCityData杂项数据")
    if self.playerInfo == nil then 
        self.playerInfo = {}
    end

    self.playerInfo.waterNum         = tonumber(tmp.waterNum)
    self.playerInfo.waterRestoreTime = tonumber(tmp.waterRestoreTime)
    self.playerInfo.stealNum         = tonumber(tmp.stealNum)
    self.playerInfo.stealRestoreTime = tonumber(tmp.stealRestoreTime)
    self.playerInfo.maxFarmLandNum   = tonumber(tmp.maxFarmLandNum)
    self.playerInfo.skyCityHonor     = tonumber(tmp.skyCityHonor)
    self.playerInfo.skyCityIndex     = tonumber(tmp.skyCityIndex)

    -- if tmp.collectUids then 
    --     local cctl = Drequire("game.SkyCity.Collect.SkyCityCollectController").getInstance()
    --     cctl:addUids(tmp.collectUids)
    -- end
end

function SkyCityEntranceController:InitSkyCityItems( dict )
    local tmp = arrayToLuaTable(dict)
	local ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
    ctl:InitSkyCityItems( tmp )
end

function SkyCityEntranceController:InitSkyCityUserDecorations( dict )
    local tmp = arrayToLuaTable(dict)
    local ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
	dump(tmp, "skycity装饰品数据")
    ctl:InitSkyCityDecorations(tmp)
end

function SkyCityEntranceController:onItemChangePush( dict )
    local tmp = dictToLuaTable(dict)
    dump(tmp,"背包变更网络数据")
    local ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
    ctl:onItemChange( tmp.items )
end

function SkyCityEntranceController:InitSkyCityScience( dict )
    local tmp = dictToLuaTable(dict)
    dump(tmp, "家园科技网络数据")
    local ctl = require("game.SkyCity.Science.SkyCityScienceController").getInstance()
    ctl:InitSkyCityScience( tmp.scienceArr )
end

function SkyCityEntranceController:skyCityHonorChange( dict )
    if self.playerInfo == nil then 
        self.playerInfo = {}
    end
    local tmp = dictToLuaTable(dict)

    if self.playerInfo.initSkyCityHonor then 
        self.playerInfo.prevSkyCityHonor = self.playerInfo.skyCityHonor
    else
        self.playerInfo.initSkyCityHonor = true
        self.playerInfo.prevSkyCityHonor = tonumber(tmp.newValue)
    end

    self.playerInfo.skyCityHonor = tonumber(tmp.newValue)
end

-------------------------------------------------------------------------------------------------
------------------------------------------ net --------------------------------------------------
-------------------------------------------------------------------------------------------------


--[[********************************************************************************************
 * reqEnter -- 进入 天空家园 网络请求                                                             *
 *                                                                                             *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        haveSkyCity	boolean	玩家是否有家园                                                   *
 *        serverId	int	没有家园的默认服务器id                                                    *
 *        worldId	int	没有家园的默认图id                                                       *
 *        object serverInfo                                                                    *
 *        String uid         该uid服务器设计的和game服uid一致，但也需要处理，防止设计变更              *
 *        String loginKey    这个key 每次进家园 都会给个新的，是进入家园服的凭证                       *
 *                                                                                             *
 *=============================================================================================]]
-- function SkyCityEntranceController:reqEnter()
--     utils.requestServer('skyCity.enter', nil, nil, function ( tbl, params )
--         dump(tbl)
--         if tbl.haveSkyCity == "1" then 
--             SceneController:call("setChangeSceneType", BattleChangeType.SkyCity)
--             GameController:call("crossServerHandler", params, true)
--             CCSafeNotificationCenter:postNotification("removeAllHint")
--             SceneController:call("clearShowBG")
--         else
--             self.curServerId = tonumber(tbl.serverId)
--             self.curWorldId  = tonumber(tbl.worldId)
--             self.curPointId  = tonumber(tbl.pointId)

--             --没有租赁任何地块
--             SkyCityController:call("share"):call("enterWorldMap", 
--                                                 tonumber(tbl.serverId), 
--                                                 tonumber(tbl.worldId), 
--                                                 tonumber(tbl.pointId),
--                                                 self:getTileMapFileName())
--         end
-- 	end)
-- end

--[[********************************************************************************************
 * reqExit -- 退出 天空家园 网络请求                                                              *
 *                                                                                             *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        object serverInfo                                                                    *
 *        String uid         该uid 为 game服的uid                                               *
 *                                                                                             *
 *=============================================================================================]]
-- function SkyCityEntranceController:reqExit()
--     utils.requestServer('skyCity.exit', nil, nil, function ( tbl, params )
--         GameController:call("removeWaitInterface")
--         SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
--         GameController:call("crossServerHandler", params, true)
--         CCSafeNotificationCenter:postNotification("removeAllHint")
--         SceneController:call("clearShowBG")
-- 	end)
-- end


--[[********************************************************************************************
 * reqLease -- 租赁 天空家园 网络请求                                                              *
 *                                                                                             *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        serverId	int	家园的服务器id                                                           *
 *        worldId	int	家园的图id                                                              *
 *        pointId	int	家园的点id                                                              *
 *                                                                                             *
 *=============================================================================================]]
-- function SkyCityEntranceController:reqLease(serverId, worldId, pointId)
--     dump(serverId)
--     dump(worldId)
--     dump(pointId)
--     utils.requestServer('skyCity.lease', 
--     {{"serverId", CCInteger:create(tonumber(serverId))},
--      {"worldId", CCInteger:create(tonumber(worldId))},
--      {"pointId", CCInteger:create(tonumber(pointId))}},
--      nil, function ( tbl, params )
--         if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
--             LuaController:flyHint("", "", getLang(tbl.errorCode))
--             return
--         end
--         SkyCityEntranceController:Enter()
--     end)
-- end

-- function SkyCityEntranceController:reqLeaseInfo(serverId, worldId, pointId, callback)
--     utils.requestServer('skyCity.getData', 
--     {{"serverId", CCInteger:create(tonumber(serverId))},
--      {"worldId", CCInteger:create(tonumber(worldId))},
--      {"pointId", CCInteger:create(tonumber(pointId))}},
--      nil, function ( tbl, params )
--         if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
--             LuaController:flyHint("", "", getLang(tbl.errorCode))
--             return
--         end
--         dump(tbl)

--         if callback then 
--             callback(tbl)
--         end
--     end)
-- end

-- function SkyCityEntranceController:openLeaseView(serverId, worldId, pointId)
--     local view = Drequire("game.SkyCity.Lease.SkyCityLeaseView"):create(serverId, worldId, pointId)
--     PopupViewController:addPopupView(view)
-- end

function SkyCityEntranceController:getPlayerInfo()
    if self.playerInfo == nil then 
        self.playerInfo = {}
        self.playerInfo.initSkyCityHonor = false
        self.playerInfo.skyCityHonor = 0
        self.playerInfo.prevSkyCityHonor = 0
    end

    return self.playerInfo
end

-- function SkyCityEntranceController:enterInner(serverId, worldId, pointId)
--     local currentSceneId = SceneController:call("getCurrentSceneId")
--     if currentSceneId == SCENE_ID_SKYCITY_WORLD then 
--         SceneController:call("gotoScene", SCENE_ID_SKYCITY_INNER)
--     end
-- end

return SkyCityEntranceController
