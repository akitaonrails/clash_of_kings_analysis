--[[
	领主提升排行榜界面
	2018.6.4	Awen
]]

local LordUpRankView = class("LordUpRankView",
    function()
        return PopupBaseView:create()
    end
)
LordUpRankView.__index = LordUpRankView

function LordUpRankView.create( _actId,_index,_data )
	local view = LordUpRankView.new()
	Drequire("game.activity.week.LordUpRankView_ui"):create(view, 1)
	if view:initView(_actId,_index,_data) == false then
		return nil
	end
  	return view
end

function LordUpRankView:initView( _actId,_index,_data )
	Dprint("LordUpRankView:initView _index", _index)
	
	-- 请求最新数据
	ActivityWeekController.getInstance():reqRank(_actId)

	self.v_pageData = _data
	-- dump(self.v_pageData, "LordUpRankView:initView v_pageData")
	if self.v_pageData then
		local _tabSize = #self.v_pageData
		self.ui.m_tabNode:setVisible(_tabSize==3 or _tabSize==2)
		self.ui.m_tabListNode:setVisible(_tabSize > 3)

		if _tabSize > 3 then
			Dprint("LordUpRankView:initView _tabSize", _tabSize)
			
			local scrollView = cc.ScrollView:create()
		    if scrollView ~= nil then
		        scrollView:setViewSize(self.ui.m_tabListNode:getContentSize())
		        scrollView:setPosition(cc.p(0,0))
		        scrollView:setScale(1.0)
		        scrollView:ignoreAnchorPointForPosition(true)
		        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		        self.ui.m_tabListNode:addChild(scrollView);

				scrollView:getContainer():removeAllChildren()
			    local _width = 0
			    local _cellWidth = 0
			    for i,v in ipairs(self.v_pageData) do
		    		local cell = Drequire("game.activity.week.LordUpTabCell").create(i, v.name)
			    	scrollView:addChild(cell)
					cell:setPositionX(_width)
			    	_width = _width + cell:getContentSize().width
			    	if _cellWidth==0 then
			    		_cellWidth = cell:getContentSize().width
			    	end
			    end

			    local cW = self.ui.m_tabListNode:getContentSize().width
			    scrollView:setContentSize(CCSize(_width, self.ui.m_tabListNode:getContentSize().height))
			    if _index<4 then
			    	scrollView:setContentOffset(CCPoint(0, 0))
			    elseif _index+3>_tabSize then
			    	scrollView:setContentOffset(CCPoint(cW - _width, 0))
			    else
			    	_width = (_index - 1)*_cellWidth
			    	scrollView:setContentOffset(CCPoint(cW - _width, 0))
			    end
		    end
		elseif _tabSize==3 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang(self.v_pageData[1].name))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang(self.v_pageData[2].name))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab3, getLang(self.v_pageData[3].name))
		elseif _tabSize==2 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang(self.v_pageData[1].name))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang(self.v_pageData[2].name))
			self.ui.m_tab3:setVisible(false)

			local _size = self.ui.m_tab1:getContentSize()
			local _rowWidth = _size.width * 3
			local _width = _rowWidth / 2
			local _posX = _rowWidth / 4
			self.ui.m_tab1:setPreferredSize(cc.size(_width, _size.height))
			self.ui.m_tab1:setPositionX(-_posX)
			self.ui.m_tab2:setPreferredSize(cc.size(_width, _size.height))
			self.ui.m_tab2:setPositionX(_posX)
		else
			local _offset = self.ui.m_tabListNode:getContentSize().height
			self.ui.m_noTabNode:setPositionY(self.ui.m_noTabNode:getPositionY() + _offset)
			local _size = self.ui.m_tableViewRank:getViewSize()
			self.ui.m_tableViewRank:setContentSize(cc.size(_size.width, _size.height + _offset))
			self.ui.m_tableViewRank:setViewSize(cc.size(_size.width, _size.height + _offset))			

			self.ui.m_tableViewReward:setContentSize(cc.size(_size.width, _size.height + _offset))
			self.ui.m_tableViewReward:setViewSize(cc.size(_size.width, _size.height + _offset))
		end
	end

	-- 
	self.ui.m_timeLabel:setString(getLang('154025'))		--154025=排行榜每10分钟更新一次

	self.ui.m_scoreLabel:setString(getLang('105815'))		--105815=我的积分
	self.ui.m_rankLabel:setString(getLang('105816'))		--105816=我的排名
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_rankBtn, getLang('105825'))	--105825=活动排名
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang('105848'))	--105848=活动奖励

	self.ui.m_rankL:setString(getLang('170008'))			--170008=排名
	self.ui.m_nameL:setString(getLang('140054'))			--140054=名称
	self.ui.m_rewardL:setString(getLang('140041'))			--140041=排名奖励
	self.ui.m_scoreL:setString(getLang('140096'))			--140096=个人积分

	self.ui.m_msgLabel:setString(getLang('170042'))			--170042=暂无排名
	self:changeTab(_index)
	return true
end

function LordUpRankView:onClickTab1(  )
    Dprint('LordUpRankView:onClickTab1')
    self:changeTab(1)
end

function LordUpRankView:onClickTab2(  )
    Dprint('LordUpRankView:onClickTab2')
    self:changeTab(2)
end

function LordUpRankView:onClickTab3(  )
    Dprint('LordUpRankView:onClickTab2')
    self:changeTab(3)
end

function LordUpRankView:changeTab( index )
    if self.v_tabIndex==index then
        return
    end

    self.v_tabIndex = index
    self:refresh()
end

function LordUpRankView:refresh(  )
    Dprint('LordUpRankView:refresh', self.v_tabIndex,self.ui.m_tabNode:isVisible() )
    if self.ui.m_tabNode:isVisible() then
        self.ui.m_tab1:setEnabled(self.v_tabIndex ~= 1)
        self.ui.m_tab2:setEnabled(self.v_tabIndex ~= 2)
        self.ui.m_tab3:setEnabled(self.v_tabIndex ~= 3)
    end

    if self.v_pageData[self.v_tabIndex] then
		local _score = self.v_pageData[self.v_tabIndex].score
		self.ui.m_score:setString(_score)

		local _rank = self.v_pageData[self.v_tabIndex].rank
		if _rank then
			self.ui.m_rank:setString(_rank)
		else
			self.ui.m_rank:setString('9999+')
		end
		self.v_btnIndex = 0
	    self:changeBtn(1)
	end
end

function LordUpRankView:changeTabWithData( data )
	local _index = tolua.cast(data,"CCInteger"):getValue()
    Dprint('LordUpRankView:changeTabWithData', _index)
    self.v_tabIndex = 0
    self.v_btnIndex = 0
    self:changeTab(_index)
end

function LordUpRankView:onClickRankBtn(  )
	self:changeBtn(1)
end

function LordUpRankView:onClickRewardBtn(  )
	self:changeBtn(2)
end

function LordUpRankView:changeBtn( index )
	if self.v_btnIndex==index then
		return
	end

	self.v_btnIndex = index
	self.ui.m_rankBtn:setEnabled(index ~= 1)
	self.ui.m_rewardBtn:setEnabled(index ~= 2)

	self.ui.m_rankL:setVisible(index == 1)
	self.ui.m_nameL:setVisible(index == 1)
	self.ui.m_rewardL:setVisible(index == 2)
	self.ui.m_scoreL:setVisible(index == 1)

	-- dump(self.v_pageData[self.v_tabIndex].rank_reward,'LordUpRankView:changeBtn '..index)

	self.ui.m_tableViewRank:setVisible(index == 1)
	self.ui.m_tableViewReward:setVisible(index == 2)
	local _data = {}
	if index==1 then
		_data = ActivityWeekController.getInstance():getActRank(self.v_pageData[self.v_tabIndex].rank_key)
		if _data then
			self.ui:setTableViewDataSource('m_tableViewRank', _data)
			self.ui.m_msgLabel:setVisible(#_data<1)
		else
			self.ui.m_tableViewRank:setVisible(false)
			self.ui.m_msgLabel:setVisible(true)
		end
	else
		self.ui.m_msgLabel:setVisible(false)
		for i,v in ipairs(self.v_pageData[self.v_tabIndex].rank_reward) do
			local items = string.split(v, ';')
			if items and #items>=2 then
				local rwdList = arrayToLuaTable(GlobalData:call("getCachedRewardData", items[2]))
				if #rwdList == 0 then
					GlobalData:call("checkAndRequestRewardData", items[2])
				else
					table.insert(_data, {type='title', rank=items[1]})
					for i,v in ipairs(rwdList) do
						table.insert(_data, v)
					end
				end
			end
		end

		dump(_data,'LordUpRankView:changeBtn 2'..index)
		self.ui:setTableViewDataSource('m_tableViewReward', _data)
	end
end

function LordUpRankView:onEnter()
	UIComponent:call("showPopupView", 0)
	self = tolua.cast(self, "PopupBaseView")
	self:call("setModelLayerPosition", self.ui.m_topLayer:getPosition())

	CCSafeNotificationCenter:call("postNotification", "LordUpTabCell.refresh", CCInteger:create(self.v_tabIndex))
	registerScriptObserver(self, self.refresh, "LordUpRankView.refresh")
	registerScriptObserver(self, self.changeTabWithData, "LordUpRankView.changeTabWithData")

	for i,v in ipairs(self.v_pageData[self.v_tabIndex].rank_reward) do
		local items = string.split(v, ';')
		if items and #items>=2 then
			local rwdList = arrayToLuaTable(GlobalData:call("getCachedRewardData", items[2]))
			if #rwdList == 0 then
				GlobalData:call("checkAndRequestRewardData", items[2])
			end
		end
	end
end

function LordUpRankView:onExit()
	unregisterScriptObserver(self, "LordUpRankView.refresh")
	unregisterScriptObserver(self, "LordUpRankView.changeTabWithData")
end

return LordUpRankView