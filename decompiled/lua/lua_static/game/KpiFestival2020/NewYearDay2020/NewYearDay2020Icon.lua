-- @Author: tangwen
-- @Desc:   元旦入口
-- @Note:   None
local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Icon")
local NewYearDay2020Icon = class("NewYearDay2020Icon", superClass)

function NewYearDay2020Icon.create(iconSize, contentSize)
	CCLoadSprite:call("loadDynamicResourceByName", require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():getDynRes())
	local view = NewYearDay2020Icon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		view:handleEndTime()
		return view
	end
end

function NewYearDay2020Icon:handleEndTime(  )
	local _,ed = require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():isActivityOpenWithTime()
	if ed then
		utils.getExtendClass( 'alarmClock' ):create(self,ed,function (  )
			self:setVisible( false )
		end)
	end
end

function NewYearDay2020Icon:getMgrIns(  )
	return require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance()
end

return NewYearDay2020Icon