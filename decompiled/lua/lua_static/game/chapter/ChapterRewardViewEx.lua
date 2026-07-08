--[[ 
	章节全部领取界面
 ]]

 local ChapterRewardViewEx = class("ChapterRewardViewEx", function() return PopupBaseView:create() end )
 ChapterRewardViewEx.__index = ChapterRewardViewEx

function ChapterRewardViewEx:create()
	local view = ChapterRewardViewEx.new()
	Drequire("game.chapter.ChapterRewardViewEx_ui"):create(view,1)
	if view:initView() then
		return view
	end
end

function ChapterRewardViewEx:initView()
	local _curChapter = ChapterController.getInstance():getChapterBase()
	local _curChapterTitle = CCCommonUtilsForLua:call("getPropByIdGroup","story_group",_curChapter.id,"title")
	self.ui.m_labelDes1:setString(getLang("9700466", getLang(_curChapterTitle)))
	
	local _rewardList = {}
	local _baseTask = ChapterController:getInstance().m_base_task
	local _rwdArr = GlobalData:call("getCachedRewardData", _baseTask.taskReward)
	for _,v in ipairs(arrayToLuaTable(_rwdArr) or {}) do
		table.insert(_rewardList, v)
	end
	-- dump(_rewardList, "ChapterRewardViewEx:initView 1")

	-- 奖励列表
	local _scrollSize = self.ui.m_nodeRewards:getContentSize()
	local _scrollView = cc.ScrollView:create()
	_scrollView:setViewSize(_scrollSize)
	_scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.ui.m_nodeRewards:addChild(_scrollView)
	
	for i,v in ipairs(_rewardList) do
		local _cell = Drequire("game.chapter.ChapterRewardIconCell"):create()
		local _cellSize = _cell:getContentSize()
		_cell:setPosition(((i - 1) % 4) * (_cellSize.width + 20) + 20, -math.floor((i - 1) / 4) * (_cellSize.height + 20))
		_cell:refreshCell(v, i)
		_scrollView:addChild(_cell)
	end
	local _height = math.max(math.floor((#_rewardList) / 4),1) * 120 --至少是1*120,奖励少于4个时位置跑上放不可见区域了
	_scrollView:setContentSize(cc.size(_scrollSize.width, _height))
	_scrollView:setContentOffset(cc.p(0, _scrollSize.height - _height))

	-- 任务
	self.v_taskList = {}
	table.insert(self.v_taskList, _baseTask.id)
	for k,v in pairs(ChapterController.getInstance().task_list or {}) do 
		if v.state == '1' then --完成,未领奖
			table.insert(self.v_taskList, v.id)
			self.ui.m_labelDes2:setVisible(true)
		end
	end

	dump(self.v_taskList, "ChapterRewardViewEx:initView 2")

	-- 初始化设置
	self.ui.m_labelTitle:setScale(5)
	self.ui.m_sprTitleLeft:setOpacity(0)
	self.ui.m_sprTitleRight:setOpacity(0)
	self.ui.m_nodeContent:setScaleY(0)
	require("game.controller.OnlineTimeController").getInstance():resetAllTaskDoen()
	return true
end

function ChapterRewardViewEx:onEnter() 
	-- 标题动画
	local _titleSeq = cc.Sequence:create(cc.EaseSineIn:create(cc.ScaleTo:create(0.5, 1)))
	self.ui.m_labelTitle:runAction(_titleSeq)

	-- 标题左侧背景动画
	local _leftSeq = cc.Sequence:create(
		cc.DelayTime:create(0.2),
		cc.FadeIn:create(0.3)
	)
	self.ui.m_sprTitleLeft:runAction(_leftSeq)
	
	-- 标题右侧背景动画
	local _rightSeq = cc.Sequence:create(
		cc.DelayTime:create(0.2),
		cc.FadeIn:create(0.3)
	)
	self.ui.m_sprTitleRight:runAction(_rightSeq)

	-- 主内容动画
	local _contentSeq = cc.Sequence:create(
		cc.DelayTime:create(0.5),
		cc.EaseSineIn:create(cc.ScaleTo:create(0.3, 1))
	)
	self.ui.m_nodeContent:runAction(_contentSeq)
end

function ChapterRewardViewEx:onAllAwardButtonClick(pSender, event)
	ChapterController.getInstance():setTaskStatus(true)
	ChapterController:getInstance():reqAllReward(self.v_taskList)

    -- 请求下一章数据	
	local delay = cc.DelayTime:create(1)
	local function callback() 
		PopupViewController:call("removeAllPopupView")
		local chapter_id = ChapterController:getInstance().m_base.id
		local finish = CCCommonUtilsForLua:getPropById(chapter_id,"finish")
		if finish ~= nil and tonumber(finish) == 1 then 
			ChapterController:getInstance():setIsOldAccount(true)
			ChapterController:getInstance():sendGetChapterList()
			return 
		else 
			local _config = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "33102000", "k1")
			local _isGuide = false
			if _config then
				local _list = string.split(_config, '|')
				local _index = tonumber(ChapterController:getInstance().index)
				if _index <= #_list then
					_isGuide = true
				end
			end

			if (not _isGuide) then
				ChapterController:getInstance():openChapterView()
			else
				ChapterController:getInstance():sendGetChapterList()
			end
		end
    end
    call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(delay, call)
    self:runAction(sequence)
end

return ChapterRewardViewEx
