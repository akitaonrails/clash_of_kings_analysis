--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          信息面板                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
 
local TerritorialWarInfoView = class("TerritorialWarInfoView", function() return PopupBaseView:create() end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarInfoView:create(data)
    local view = TerritorialWarInfoView.new()
	Drequire("game.territorialWar.battleview.TerritorialWarInfoView_ui"):create(view, 0)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarInfoView:initView(data)
    self.ui.m_title:setString( getLang(data.title) ) 
    self.ui.m_des:setString( getLang(data.des)) 
end

 --[[********************************************************************************************
 * onCloseClick -- 关闭窗口                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarInfoView:onCloseClick()
    self:call("closeSelf")
end

return TerritorialWarInfoView