--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       MainUI 装饰器                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local MainUIActions = class("MainUIActions")

--[[********************************************************************************************
 * showC -- 显示主ui                                                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function MainUIActions:showC(config, callback)
    local state = UIComponent:call("getInstance"):call("getMainUiState")
    if state == true then 
        UIComponent:call("getInstance"):call("setMainUiState", false)
    end
    callback( config )
end

--[[********************************************************************************************
 * hideC -- 隐藏主ui                                                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function MainUIActions:hideC(config, callback)
    local state = UIComponent:call("getInstance"):call("getMainUiState")
    if state == false then 
        UIComponent:call("getInstance"):call("setMainUiState", true)
    end
    callback( config )
end

--[[********************************************************************************************
 * rmAllPopupViewC -- 关闭所有弹窗                                                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function MainUIActions:rmAllPopupViewC(config, callback)
    PopupViewController:call("removeAllPopupView")
    callback( config )
end

return MainUIActions