-- @Author: tangwen
-- @Date:   2019-06-06 16:52:56
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:10

local TimeTreasurePreview = class("TimeTreasurePreview", PopupBaseView)

function TimeTreasurePreview:ctor()
end
   

function TimeTreasurePreview:create()
    local view = TimeTreasurePreview.new()
    Drequire("game.activity.TimeTreasure.TimeTreasurePreview_ui"):create(view, 0)
    if view:initView() then return view end
end

function TimeTreasurePreview:onEnter()

end

function TimeTreasurePreview:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function TimeTreasurePreview:onExit()
  
end

function TimeTreasurePreview:initView()
	self.m_mgrIns = require("game.activity.TimeTreasure.TimeTreasureMgr").getInstance()
	local data = self.m_mgrIns.m_curData
	self.m_data = data
	local ids = {}
	for i,v in ipairs(data.timeAndSpaceTreasureArray or {}) do
		table.insert(ids,v.reward)
	end
	self:getRewardRequester():startReqIds(ids)

	self.ui.m_titleTxt:setString(getLang("660042"))
	self:registerTouchFuncs()
    return true
end

function TimeTreasurePreview:getRewardRequester(  )
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function TimeTreasurePreview:onGetRewardDetailBack( data,fromType )
	local res = {}
	for _,v in ipairs(self.m_data.timeAndSpaceTreasureArray) do
		local rwd = v.reward
		local find_info = table.find(data,function ( cur )
			return cur.id == rwd
		end)

		local tv = clone(v)
		if find_info then
			tv.rewardArray = find_info.data
			table.insert(res,tv)
		end
	end

	self.ui:setTableViewDataSource("m_contentTable", res)
end

function TimeTreasurePreview:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function TimeTreasurePreview:onTouchMoved(x, y)

end

function TimeTreasurePreview:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

return TimeTreasurePreview