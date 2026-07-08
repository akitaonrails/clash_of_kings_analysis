--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            网络包装                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarCmd = class("TerritorialWarCmd")

function TerritorialWarCmd:create()
    local cmd = TerritorialWarCmd.new()
    return cmd
end

-------------------------------------------------------------------------------------------------
--------------------------------------------- 战场外 ---------------------------------------------
-------------------------------------------------------------------------------------------------

-- 协议文档 http://10.1.3.209:8181/docs/a/a-1e1agirmcppn0

--[[********************************************************************************************
 * reqGetData -- 战场外 信息                                                                     *
 * http://10.1.3.209:8181/docs/a/a-1e1agirmcppn0                                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqGetData()
    utils.requestServer("territorialWar.data", nil, nil, function ( tbl )
        TerritorialWarController.getInstance():updateDataFromNet(tbl)
	end )
end

--[[********************************************************************************************
 * reqR4 -- 设置R4可以报名                                                                       *
 * http://10.1.3.209:8181/docs/a/a-1e1agirmcppn0#9m2sda                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqR4()
    utils.requestServer("territorialWar.seting", nil, nil, function ( tbl )
        TerritorialWarController.getInstance():updateR4Select(tbl)
	end )
end

--[[********************************************************************************************
 * reqSignUp -- 报名                                                                            *
 * http://10.1.3.209:8181/docs/a/a-1e1agirmcppn0#9m2sda                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqSignUp(signGroup)
    local reqData = {{"signGroup",CCInteger:create(signGroup)}}
    utils.requestServer("territorialWar.signup", reqData, nil, function ( tbl )
        TerritorialWarController.getInstance():updateSignUpRet(tbl)
	end )
end







-------------------------------------------------------------------------------------------------
--------------------------------------------- 战场内 ---------------------------------------------
-------------------------------------------------------------------------------------------------


--[[********************************************************************************************
 * reqChangeDirection -- 战场内积分详情                                                           *
 * http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#gj9uip                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqScoreInfo()
    utils.requestServer("territorialWar.scoreInfo", nil, nil, function ( tbl )
        -- Dprint("reqScoreInfo get!!!!")
        -- dump(tbl, "reqScoreInfo data")
        TerritorialWarController.getInstance():onOpenScoreInfoWindowNetData(tbl)
	end )
end

--[[********************************************************************************************
 * reqChangeDirection -- 拉取马车数据                                                            *
 * http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#6ky3vk                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqCarriageInfo()
    utils.requestServer("territorialWar.carriageInfo", nil, nil, function ( tbl )
        -- Dprint("reqCarriageInfo get!!!!")
        -- dump(tbl, "reqCarriageInfo data")
        TerritorialWarController.getInstance().carrCtl:updateInfo(tbl)
	end )
end

--[[********************************************************************************************
 * reqChangeDirection -- 拉取小地图数据                                                          *
 * http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#dccawc                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqMiniMapInfo()
    utils.requestServer("territorialWar.miniMap", nil, nil, function ( tbl )
        -- Dprint("reqMiniMapInfo get!!!!")
        -- dump(tbl, "reqMiniMapInfo data")
        TerritorialWarController.getInstance():updateMiniMapInfo(tbl)
	end )
end

--[[********************************************************************************************
 * reqChangeDirection -- 改变建筑方向                                                            *
 * http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#at5afq                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqChangeDirection(buildingId, dir, callback)
    utils.requestServer("territorialWar.changeDirection",  { 
        {"buildingId",CCString:create(buildingId)},
        {"direction",CCInteger:create(dir)}}, callback, function ( tbl )
        -- Dprint("reqChangeDirection get!!!!")
        -- dump(tbl, "reqChangeDirection data")
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end

--[[********************************************************************************************
 * reqResetBuilding -- 重置建筑                                                                 *
 * http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc#4fmlyq                                        *
 *                                                                                             *
 *=============================================================================================]]
 function TerritorialWarCmd:reqResetBuilding(buildingId, resetBuildingId, callback)
    utils.requestServer("territorialWar.resetBuilding",  { 
        {"buildingId",CCString:create(buildingId)},
        {"resetBuildingId",CCString:create(resetBuildingId)}}, callback, function ( tbl )
        -- Dprint("reqResetBuilding get!!!!")
        -- dump(tbl, "reqResetBuilding data")
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end

--[[********************************************************************************************
 * reqAllBuildingLog -- 获取所有已存档的建筑日志                                                   *
 *                      territorialWar.buildingLog                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCmd:reqAllBuildingLog(callback)
    utils.requestServer("territorialWar.buildingLog",  nil, callback, function ( tbl )
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end

--[[********************************************************************************************
 * reqRunGuide -- 记录引导次数                                                                   *
 *                territorialWar.guide                                                         *
 *                TWFguide    bool true表示需要引导                                              *
 *                TWFguideNum int  已经引导次数                                                  *
 *                                                                                             *
 *=============================================================================================]]
 function TerritorialWarCmd:reqRunGuide(callback)
    utils.requestServer("territorialWar.guide",  nil, callback, function ( tbl )
        if tbl.__localArg__ then tbl.__localArg__(tbl) end
	end )
end
return TerritorialWarCmd