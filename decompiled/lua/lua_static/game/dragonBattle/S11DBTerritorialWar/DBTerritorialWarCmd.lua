--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            网络包装                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarCmd = class("DBTerritorialWarCmd")

function DBTerritorialWarCmd:create()
    local cmd = DBTerritorialWarCmd.new()
    return cmd
end

-------------------------------------------------------------------------------------------------
--------------------------------------------- 战场内 ---------------------------------------------
-------------------------------------------------------------------------------------------------


--[[********************************************************************************************
 * -- 战场内积分详情                                                                             *
 * http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#gj9uip                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCmd:reqScoreInfo()
    utils.requestServer("territorialWar.scoreInfo", nil, nil, function ( tbl )
        -- Dprint("reqScoreInfo get!!!!")
        -- dump(tbl, "reqScoreInfo data")
        DBTerritorialWarController.getInstance():onOpenScoreInfoWindowNetData(tbl)
	end )
end

--[[********************************************************************************************
 * -- 拉取马车数据                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCmd:reqCarriageInfo()
    utils.requestServer("dragonBattleTw.carriageInfo", nil, nil, function ( tbl )
        -- Dprint("reqCarriageInfo get!!!!")
        -- dump(tbl, "reqCarriageInfo data")
        DBTerritorialWarController.getInstance().carrCtl:updateInfo(tbl)
	end )
end

--[[********************************************************************************************
 * -- 拉取小地图数据                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCmd:reqMiniMapInfo()
    utils.requestServer("dragonBattleTw.miniMap", nil, nil, function ( tbl )
        -- Dprint("reqMiniMapInfo get!!!!")
        -- dump(tbl, "reqMiniMapInfo data")
        DBTerritorialWarController.getInstance():updateMiniMapInfo(tbl)
	end )
end

--[[********************************************************************************************
 * reqChangeDirection -- 改变建筑方向                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCmd:reqChangeDirection(buildingId, dir, callback)
    utils.requestServer("dragonBattleTw.changeDirection",  { 
        {"buildingId",CCString:create(buildingId)},
        {"direction",CCInteger:create(dir)}}, callback, function ( tbl )
        -- Dprint("reqChangeDirection get!!!!")
        -- dump(tbl, "reqChangeDirection data")
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end

--[[********************************************************************************************
 * reqResetBuilding -- 重置建筑                                                                 *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarCmd:reqResetBuilding(buildingId, resetBuildingId, callback)
    utils.requestServer("dragonBattleTw.resetBuilding",  { 
        {"buildingId",CCString:create(buildingId)},
        {"resetBuildingId",CCString:create(resetBuildingId)}}, callback, function ( tbl )
        -- Dprint("reqResetBuilding get!!!!")
        -- dump(tbl, "reqResetBuilding data")
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end

--[[********************************************************************************************
 * reqAllBuildingLog -- 获取所有已存档的建筑日志                                                   *
 *                     dragonBattleTw.allBuildingLog                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCmd:reqAllBuildingLog(callback)
    utils.requestServer("dragonBattleTw.allBuildingLog",  nil, callback, function ( tbl )
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end

--[[********************************************************************************************
 * reqOneBuildingLog -- 获取对应建筑的战场日志                                                     *
 *                     dragonBattleTw.buildingLog                                              *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarCmd:reqOneBuildingLog(buildingId, callback)
    utils.requestServer("dragonBattleTw.buildingLog",  { 
        {"buildingId",CCString:create(buildingId)} }, callback, function ( tbl )
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end

-- --[[********************************************************************************************
--  * reqRunGuide -- 记录引导次数                                                                   *
--  *                territorialWar.guide                                                         *
--  *                TWFguide    bool true表示需要引导                                              *
--  *                TWFguideNum int  已经引导次数                                                  *
--  *                                                                                             *
--  *=============================================================================================]]
--  function DBTerritorialWarCmd:reqRunGuide(callback)
--     utils.requestServer("territorialWar.guide",  nil, callback, function ( tbl )
--         if tbl.__localArg__ then tbl.__localArg__(tbl) end
-- 	end )
-- end
return DBTerritorialWarCmd