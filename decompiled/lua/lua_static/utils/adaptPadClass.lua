-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:适配pad界面
]]

local superClass = require("utils.adapDeviceBottom")
local adaptPadClass = class("adaptPadClass",superClass)
utils.adaptPadClass = adaptPadClass

function adaptPadClass:adaptForPad( ui_arr,img_arr,layer_arr )
	if CCCommonUtilsForLua:isIosAndroidPad() then
		superClass.adaptForDevice(self,ui_arr,img_arr,layer_arr)
	end
end

return adaptPadClass