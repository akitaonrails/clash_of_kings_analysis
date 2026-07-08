--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         MapM 装饰器                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

 local MapMActions = class("MapMActions")

 --[[********************************************************************************************
  * ClickC -- 点击地块                                                                           *
  *                                                                                             *
  * PARMA:                                                                                      *
  *       config:   要点击的地块的xy格子数                                                         *
  *       callback: 完成后的回调                                                                  *
  *                                                                                             *
  *=============================================================================================]]
 function MapMActions:ClickC(config, callback)
   local params = string.split( config.origin.param , ";" )
   local posX = tonumber(params[1])
   local posY = tonumber(params[2])
   local index = WorldController:call("getIndexByPoint", ccp(posX, posY))
   WorldMapView:call("openTilePanel", index)
   callback( config )
 end

 --[[********************************************************************************************
  * SetScale -- 设置地图缩放                                                                      *
  *                                                                                             *
  * PARMA:                                                                                      *
  *       config:   要缩放的系数                                                                  *
  *       callback: 完成后的回调                                                                  *
  *                                                                                             *
  *=============================================================================================]]
 function MapMActions:SetScaleC(config, callback)
   local params = tonumber( config.origin.param )
   local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			viewPort:call("setCurZoomScale", params)
		end
	end
   callback( config )
 end
 
 return MapMActions