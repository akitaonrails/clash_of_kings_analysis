--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       内城Build 装饰器                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BuildCActions = class("BuildCActions")

--[[********************************************************************************************
 * clickBuildC -- 点击内城建筑，并弹出建筑菜单                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BuildCActions:clickBuildC(config, callback)
    local buildId = FunBuildController:call("getMaxLvBuildByType", tonumber(config.origin.param))
    if tonumber(config.origin.param) == 9990500 then 
        buildId = 9990500
    end
    if tonumber(config.origin.param) == 9990005 then 
       CCSafeNotificationCenter:call("postNotification", "MSG_CLICK_BUILD", CCInteger:create(9990005))
    else 
         local scene = ImperialScene:call("getInstance")
            scene:call("showBuildBtns",  buildId)
    end
   
    callback( config )
end

--[[********************************************************************************************
 * clickFieldC -- 点击内城空地，并弹出建造窗口                                                      *
 *                给定建筑id，随机选取一个空地并弹出                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BuildCActions:clickFieldC(config, callback)
    CCSafeNotificationCenter:postNotification(MSG_MAINSCENCE_SAVEPOS)
    local scene = ImperialScene:call("getInstance")
    local rawParam = tostring(config.origin.param or "")
    local paramArr = string.split(rawParam, ";")
    local buildType = tonumber(paramArr[1]) or tonumber(config.origin.param)
    local targetBuildId = tonumber(paramArr[2]) or 0
    local pos = FunBuildController:getPosByBuildid(buildType, false)
    scene:call("onMoveToBuildAndOpen", pos, 1)         

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("openBuildListView"), "name")
    dict:setObject(CCString:create(CC_ITOA("1")), "cityType")
    dict:setObject(CCString:create(pos), "pos")
    if targetBuildId > 0 then
        dict:setObject(CCString:create(CC_ITOA(targetBuildId)), "buildingId")
    end
    LuaController:call("openPopViewInLua", dict)
    callback( config )
end

--[[********************************************************************************************
 * clickFieldPosC -- 点击内城空地，并弹出建造窗口                                                  *
 *                   给定一个空地位置，并弹出                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BuildCActions:clickFieldPosC(config, callback)
    CCSafeNotificationCenter:postNotification(MSG_MAINSCENCE_SAVEPOS)
    local scene = ImperialScene:call("getInstance")
    local pos = tonumber(config.origin.param)
    scene:call("onMoveToBuildAndOpen", pos, 1)         

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("openBuildListView"), "name")
    dict:setObject(CCString:create(CC_ITOA("1")), "cityType")
    dict:setObject(CCString:create(pos), "pos")
    LuaController:call("openPopViewInLua", dict)
    callback( config )
end

return BuildCActions