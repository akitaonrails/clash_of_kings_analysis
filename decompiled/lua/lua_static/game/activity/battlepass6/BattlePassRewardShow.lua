--@Description: BP专用 reward奖励领取展示
local BattlePassRewardShow = class("BattlePassRewardShow", function (  )
	return PopupBaseView:call("create")
end)

function BattlePassRewardShow.create( data,title )
	local ret = BattlePassRewardShow.new(data, title)
	Drequire("game.activity.battlepass6.BattlePassRewardShow_ui"):create(ret, 1)
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function BattlePassRewardShow:ctor( data, title )
	self.data = data
	self.normalData = {}
	self.extraData = {}
	for k, v in pairs(self.data or {}) do --稀有道具
		if v.isBling == true then
			self.extraData[#self.extraData + 1] = v
		else
			self.normalData[#self.normalData + 1] = v
		end
	end
	self.titlestr = title
	self.callBack = nil
end

function BattlePassRewardShow:initSelf( )
    if nil == self.data then
    	return false
    end	
    CCCommonUtilsForLua:call("setButtonTitle", self.m_okBtn, getLang("confirm"))

	self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self.ui.m_labelTitle:setString(self.titlestr)
	local tblData = {}
	local column = 5
	for i=1,#self.normalData,column do
		local cellData = {}
		for j=i,i+column-1 do
			if j <= #self.normalData then
				cellData[#cellData+1] = self.normalData[j]
			end
		end
		table.insert(tblData, cellData)
	end
	-- 有稀有奖励
	if #self.extraData ~= 0 then
		local extraTblData = {}
		for i=1,#self.extraData,column do
			local cellData = {}
			for j=i,i+column-1 do
				if j <= #self.data then
					cellData[#cellData+1] = self.extraData[j]
				end
			end
			table.insert(extraTblData, cellData)
		end
		self.ui:setTableViewDataSource("m_tableView_1",extraTblData)
		self.ui.m_pNode30:setVisible(false)
	end
	self.ui:setTableViewDataSource("m_tableView",tblData)
	--奖励较少时列表居中
	if #tblData <= 2 then
		self.ui.m_tableView:setTouchEnabled(false)
		self.ui.m_tableView:setPositionY(-65 + 50*(#tblData-3))
	end
    return true
end

function BattlePassRewardShow:setCalllBack( call )
	self.callBack = call
end

function BattlePassRewardShow:setButtonTitle( str )
	CCCommonUtilsForLua:call("setButtonTitle", self.m_okBtn, str)
end


function BattlePassRewardShow:onClickBtnGet(  )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if nil ~= self.callBack then
		self.callBack()
	end
	self:call("closeSelf")
end


function BattlePassRewardShow:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function BattlePassRewardShow:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onClickBtnGet()
end

function BattlePassRewardShow:onCloseBtnClick(  )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

return BattlePassRewardShow