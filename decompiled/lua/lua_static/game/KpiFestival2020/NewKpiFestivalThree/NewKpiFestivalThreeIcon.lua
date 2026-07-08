-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 活动入口

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Icon")
local NewKpiFestivalThreeIcon = class("NewKpiFestivalThreeIcon", superClass)

function NewKpiFestivalThreeIcon.create(iconSize, contentSize)
	CCLoadSprite:call("loadDynamicResourceByName", require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance():getDynRes())
	local view = NewKpiFestivalThreeIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		view:handleEndTime()
		return view
	end
end

function NewKpiFestivalThreeIcon:handleEndTime(  )
	local _,ed = require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance():isActivityOpenWithTime()
	if ed then
		utils.getExtendClass( 'alarmClock' ):create(self,ed,function (  )
			self:setVisible( false )
		end)
	end
end

function NewKpiFestivalThreeIcon:getMgrIns(  )
	return require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance()
end

return NewKpiFestivalThreeIcon