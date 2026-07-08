--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          积分增加动画                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarFlyTips = class("TerritorialWarFlyTips", cc.Layer)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarFlyTips:create(data)
    local view = TerritorialWarFlyTips.new()
    Drequire("game.territorialWar.view.TerritorialWarFlyTips_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarFlyTips:initView( data )
    -- dump(data)
    self.ui.m_num:setString("+"..data.addScore)
    self:runAction(cc.Sequence:create(cc.DelayTime:create(2),cc.CallFunc:create(function (  )
		self:removeFromParent(true)
	end)))
end

return TerritorialWarFlyTips