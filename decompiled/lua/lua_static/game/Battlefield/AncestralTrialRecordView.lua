--[[
	先祖战场：战绩
	2018.8.15	Awen
]]

local AncestralTrialRcordView = class("AncestralTrialRcordView", function()
    return PopupBaseView:create()
end)
AncestralTrialRcordView.__index = AncestralTrialRcordView

--------------------------------------------------------------------------
function AncestralTrialRcordView.create( )
	local view = AncestralTrialRcordView.new()
	Drequire("game.Battlefield.AncestralTrialRecordView_ui"):create(view, 0)

	view:initView( )
  	return view
end

function AncestralTrialRcordView:initView( )
	Dprint("AncestralTrialRcordView:initView")
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
	touchNode:call("setSwallowsTouches" , true)
	
	-- 标题
	self.ui.m_labelTitle:setString(getLang('3200005'))	--3200005=战绩
	-- 
	self.ui.m_labelTitle1:setString(getLang('3200085'))	--3200085=总成绩
	self.ui.m_labelKey1:setString(getLang('3200087'))	--3200087=游戏次数
	self.ui.m_labelKey2:setString(getLang('3200088'))	--3200088=平均排名
	self.ui.m_labelKey3:setString(getLang('3200089'))	--3200089=平均击杀堡垒
	self.ui.m_labelKey4:setString(getLang('3200090'))	--3200090=累积第一名次数
	self.ui.m_labelValue1:setString(getLang('140452', 0))	--140452={0}次
	self.ui.m_labelValue2:setString(getLang('165225', 0))	--165225=第{0}名
	self.ui.m_labelValue3:setString(getLang('3200096', 0))	--3200096={0}个
	self.ui.m_labelValue4:setString(getLang('140452', 0))	--140452={0}次

	-- 
	self.ui.m_labelTitle2:setString(getLang('3200086'))		--3200086=历史记录
	self.ui.m_labelTitle2_1:setString(getLang('3200092'))	--3200092=排名
	self.ui.m_labelTitle2_2:setString(getLang('3200093'))	--3200093=积分
	self.ui.m_labelTitle2_3:setString(getLang('3200094'))	--3200094=击杀
	self.ui.m_labelTitle2_4:setString(getLang('3200095'))	--3200095=结束时间
	
	self.ui.m_labelEmpty:setString(getLang('3200098'))		--3200098=尚未进入过战场，没有历史记录
    -- 按钮
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, getLang('110031'))		--110031=确定
	BattlefieldController.getInstance():reqAncestralRecord( )
end

function AncestralTrialRcordView:refresh( dict )
	local _data = dictToLuaTable(dict)
	dump(_data,"AncestralTrialRcordView:refresh")
	if _data and _data.params then
		_data = _data.params
		-- 次数
		local _count = tonumber(_data.gameCount) or 0
		self.ui.m_labelValue1:setString(getLang('140452', _count))		--140452={0}次
		-- 平均排名
		local _rank = tonumber(_data.averageRank) or 0
		self.ui.m_labelValue2:setString(getLang('165225', _rank))		--165225=第{0}名
		-- 平均击杀堡垒
		local _kill = tonumber(_data.killNum) or 0
		self.ui.m_labelValue3:setString(getLang('3200096', _kill))		--3200096={0}个
		-- 累积第一名次数
		local _firstCount = tonumber(_data.firstCount) or 0
		self.ui.m_labelValue4:setString(getLang('140452', _firstCount))	--140452={0}次
	
		-- 
		local _total = BattlefieldController.getInstance().v_ancestralSetting['k5'] or 10
		local _tenWin = tonumber(_data.tenWin) or 0
		local _tenLose = tonumber(_data.tenLose) or 0
		self.ui.m_labelDes:setString(getLang('3200091', _total, _tenWin,_tenLose))	--3200091=最近{0}次战斗（{1}胜{2}负）
	
		if _data.history and #_data.history > 0 then
			table.sort(_data.history, function(a, b)
				local _timeA = tonumber(a.endTime) or 0
				local _timeB = tonumber(b.endTime) or 0
				return _timeA > _timeB
			end)

			self.ui:setTableViewDataSource('m_tableView', _data.history)
			self.ui.m_labelEmpty:setVisible(false)
		else
			self.ui.m_labelEmpty:setVisible(true)
			self.ui.m_tableView:setVisible(false)
		end
	end
end

function AncestralTrialRcordView:onEnter(  )
	registerScriptObserver(self, self.refresh, 'AncestralTrialRcordView:refresh')
end

function AncestralTrialRcordView:onExit(  )
	unregisterScriptObserver(self, 'AncestralTrialRcordView:refresh')
end

-- 点击关闭
function AncestralTrialRcordView:onClickBtnClose()
	PopupViewController:call("removePopupView", self)	
end

-- 点击确定
function AncestralTrialRcordView:onClickBtnOK(  )
	PopupViewController:call("removePopupView", self)
end

function AncestralTrialRcordView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function AncestralTrialRcordView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onClickBtnOK()
	end
end

return AncestralTrialRcordView