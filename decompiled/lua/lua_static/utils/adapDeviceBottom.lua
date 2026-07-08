-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 21:22:06

--[[
    描述:适配设备类
]]
local adapDeviceBottom = class("adapDeviceBottom")
utils.adapDeviceBottom = adapDeviceBottom

function adapDeviceBottom:adaptForDevice( ui_arr,img_arr,layer_arr )
	if not table.isNilOrEmpty(ui_arr) then
		for _,v in ipairs(ui_arr) do
			local tn = v.node
			assert(tn)
			if tn then
				if v.scale then
					tn:setScale(v.scale)
				end

				if v.offy then
					tn:setPositionY(tn:getPositionY() + v.offy)
				end

				if v.offx then
					tn:setPositionX(tn:getPositionX() + v.offx)
				end

				if v.offp then
					local ox,oy = tn:getPosition()
					tn:setPosition(cc.p(ox + v.offp.x,oy + v.offp.y))
				end
			end
		end
	end

	if not table.isNilOrEmpty(img_arr) then
		for _,v in ipairs(img_arr) do
			local tn = v.node
			assert(tn)
			if tn then
				tn = self:findImageNode(v)
				if v.addH then
					utils.setAnchorPointFixedPos(tn,cc.p(0.5,0))
					local ori_size = tn:getContentSize()
					tn:setPreferredSize(cc.size(ori_size.width, ori_size.height + v.addH))
				end
			end
		end
	end

	if not table.isNilOrEmpty(layer_arr) then
		for _,v in ipairs(layer_arr) do
			local tn = v.node
			assert(tn)
			if tn then
				if v.addH then
					local ori_size = tn:getContentSize()
					tn:setContentSize(cc.size(ori_size.width, ori_size.height + v.addH))
				end
			end
		end
	end
end

function adapDeviceBottom:findImageNode( info )
	if info.flag_pos then
		local all_children = info.node:getChildren()
		if not table.isNilOrEmpty(all_children) then
			for _,v in ipairs(all_children) do
				local px,py = v:getPosition()
				local dx,dy = info.flag_pos.x,info.flag_pos.y
				if math.abs(px - dx) <= 0.0001 and math.abs(py - dy) <= 0.0001 then
					return v
				end
			end
		end
	end

	return info.node
end

-- override by sub class
-- function adapDeviceBottom:beThisDevice(  )
-- 	return false
-- end

return adapDeviceBottom