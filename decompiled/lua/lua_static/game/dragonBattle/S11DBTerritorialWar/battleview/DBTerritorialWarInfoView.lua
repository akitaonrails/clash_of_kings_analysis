--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          信息面板                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
 
local DBTerritorialWarInfoView = class("DBTerritorialWarInfoView", function() return PopupBaseView:create() end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarInfoView:create(data)
    local view = DBTerritorialWarInfoView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarInfoView_ui"):create(view, 0)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarInfoView:initView(data)
    self.ui.m_title:setString( getLang(data.title) ) 
    self.ui.m_des:setString( getLang(data.des)) 
    if data.HorizontalAlignment ~= nil then
        self.ui.m_des:setHorizontalAlignment(data.HorizontalAlignment)
    end
end

 --[[********************************************************************************************
 * onCloseClick -- 关闭窗口                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarInfoView:onCloseClick()
    self:call("closeSelf")
end

return DBTerritorialWarInfoView