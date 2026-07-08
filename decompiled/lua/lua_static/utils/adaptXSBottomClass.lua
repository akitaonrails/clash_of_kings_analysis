-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:适配iphone x 底部类
]]

local superClass = require("utils.adapDeviceBottom")
local adaptXSBottomClass = class("adaptXSBottomClass",superClass)
utils.adaptXSBottomClass = adaptXSBottomClass

function adaptXSBottomClass:adaptForXS( ui_arr,img_arr,layer_arr )
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		superClass.adaptForDevice(self,ui_arr,img_arr,layer_arr)
	end
end

return adaptXSBottomClass