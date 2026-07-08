--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       Plot 装饰器                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local PlotActions = class("PlotActions")

--[[********************************************************************************************
 * dialogC -- 显示 Plot 对话                                                                    *
 *            param plot表格的id                                                                *
 *            实际功能由 c++ NewPlotView 提供                                                    *
 *            通过 c++ ScriptGuideController 来创建 NewPlotView 播放，并接听结束事件                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function PlotActions:dialogC(config, callback)
    self.config   = config
    self.callback = callback

    registerScriptObserver(self, self.onFinish, "plotPlayOverScript")
    ScriptGuideController:call("share"):call("showPlot", config.origin.param)
end

--[[********************************************************************************************
 * onFinish -- Plot 播放完成后调用此函数                                                          *
 *             NewPlotView 播放完成后，发送 plot_play_over_script 消息                            *
 *             ScriptGuideController 接到 plot_play_over_script 消息后销毁视图，并发送 同名消息到lua *
 *             lua 收到 plot_play_over_script 消息后，全局发送 plotPlayOverScript 消息，并调用此函数 *
 *                                                                                             *
 *=============================================================================================]]
function PlotActions:onFinish()
    unregisterScriptObserver(self, "plotPlayOverScript")
    self.callback( self.config )
end



return PlotActions