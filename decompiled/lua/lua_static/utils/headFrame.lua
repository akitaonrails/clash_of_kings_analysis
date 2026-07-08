-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-24 16:55:35

--[[
    描述:头像框组件, 通过itemId 可生成一个头像框
]]

local headFrame = class("headFrame",cc.Node)
utils.headFrame = headFrame

-- itemId: string
function headFrame:ctor( itemId )

    local tbl_frame = AvatarController:getInstance():findHeadFrameInfoByItemId(itemId)
    if not tbl_frame then
        return
    end
	local pic_count = tonumber(tbl_frame.pic_count)
	local pic_name = tbl_frame.pic_name
	-- pic_count = 1
	if pic_name ~= "" and pic_count > 0 then
		local frameTable = {}
		for i=1, pic_count do
			local path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"..pic_name.."/"..pic_name.."_".. tostring(i) 
			local frame = cc.SpriteFrame:create(path..".png", cc.rect(0, 0, 140, 140))
			frameTable[i] = frame
		end
		local spr = CCLoadSprite:call("createSprite", "")
		self:addChild(spr)

		if #frameTable == 1 then
			spr:setSpriteFrame(frameTable[1])
		else
			local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, 0.1)
			local frameAnimate = cc.Animate:create(frameAnimation)
			local frameRepeat = cc.RepeatForever:create(frameAnimate)
			spr:stopAllActions()
			spr:runAction(frameRepeat)
		end
	end
end

return headFrame