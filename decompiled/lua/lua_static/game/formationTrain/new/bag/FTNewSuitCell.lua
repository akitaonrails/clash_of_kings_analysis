-- @Author: haoyanwei
-- @Date:   2021-01-04 15:28:01
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-11 17:37:02
-- 套装cell
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTDetailView = Drequire('game.formationTrain.main.FTDetailView')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTNewSuitCell = class('FTNewSuitCell', CCTableViewCell)

function FTNewSuitCell:create( bagSuitSelects )
	local view = FTNewSuitCell.new()
	CCBLoadFile('FTBagSuitCell', view)
	view:initView(bagSuitSelects)
	return view
end

function FTNewSuitCell:initView(bagSuitSelects )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.bagSuitSelects = bagSuitSelects--展开的下表
    self.control = FormationTrainCtr:getInstance()
    self.configModel = self.control:getConfigModel()
    self.m_btnArrow:setSwallowsTouches(false)
end

function FTNewSuitCell:refreshCell(info , idx, ftObjs)
	--刷新基础
	self._idx = idx
	self.ftObjs = ftObjs
	self.data = info
	local combNumArr = self.configModel:getCombNums()
	local group = idx+1
	FTIconBase:setFTIcon(self.m_sprIcon, group)
	local combBase = info[2][2]--2件套绿色
	local name = combBase.name
	self.m_lblName:setString(getLang(name))
	local lastLbl = nil
	for i,num in ipairs(combNumArr) do
		local combNums = info[num]
		local desc = combNums[2].Dialog
		local descParams = { }
		for k,v in ipairs4ScatteredT(combNums) do
			local effs = self.configModel:parseEffectByComb(v)
			local strValue = self.control:getValueByValueType(effs[1].num, effs[1].effectConfig.valuetype)
			table.insert(descParams, strValue)
			table.insert(descParams, '/')
		end
		descParams[#descParams] = nil
		local nowLbl = self['m_lblSuit'..num]
		local nameNum = getLang('190002')--190002=套装加成
		desc = table.concat({nameNum, '(', num, ')', ':', getLang(desc, table.concat(descParams, ''))}, '')
		nowLbl:setString(desc)
		if lastLbl then
			nowLbl:setPositionY(lastLbl:getPositionY()-lastLbl:getContentSize().height/2-10-nowLbl:getContentSize().height/2)
		end
		lastLbl = nowLbl
	end
	--展开的内容
	self.m_sprArrow:setRotation(0)
	self.m_nodeSuit:setPositionY(0)
	self.m_nodeDetail:setVisible(false)
	if self.bagSuitSelects[idx] then
		self.m_sprArrow:setRotation(90)
	end
	if self.bagSuitSelects[idx] and ftObjs then
		self.m_nodeDetail:setVisible(true)
		local row = math.floor((#ftObjs-1)/4)+1 --几行
		local sumH = row*140+20
		self.m_nodeSuit:setPositionY(sumH)
		self.m_nodeDetail:setContentSize(cc.size(self.m_nodeDetail:getContentSize().width, sumH))
		self.m_detailBg:setPreferredSize(cc.size(self.m_detailBg:getContentSize().width, sumH))
		local children = self.m_detailBg:getChildren()
		for i,node in ipairs(children) do
			node:setVisible(false)
		end
		local startX, startY = 50, self.m_detailBg:getPreferredSize().height-10
		for i,obj in ipairs(ftObjs) do
			local idx1 = math.floor((i-1)/4)
			local idx2 = (i-1)%4
			local x = startX+60+idx2*130
			local y = startY-60-idx1*140
			local cell = self.m_detailBg:getChildByTag(i)
			local FTNewSuitItem = Drequire('game.formationTrain.new.bag.FTNewSuitItem')
			if not cell then
				cell = FTNewSuitItem:create()
				self.m_detailBg:addChild(cell)
				cell:setTag(i)
			end
			cell:setVisible(true)
			cell:refreshItem(obj, i, idx, function ( ... )
				self:onClickItem(i, idx)
			end)
			cell:setPosition(ccp(x, y))
		end
	end
end

function FTNewSuitCell:onClickDetail( ... )
	-- 展开
	if self.bagSuitSelects[self._idx] then
		self.bagSuitSelects[self._idx] = nil
	else
		self.bagSuitSelects[self._idx] = true
	end
	gNotifierCenter:trigger(Events.FTBagSuitDetailSelect, self._idx)
end

function FTNewSuitCell:onClickItem( i, idx )
	-- 点击item
	if true then
		--暂时屏蔽掉
		return
	end
	if idx ~= self._idx then
		return
	end
	local ftObj = self.ftObjs[i]
	local view = FTDetailView:create(ftObj, {btn1 = {title = getLang('9711887'), close = true, callBack = function ( ... )
		--分解
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainBreak(ftObj.uuid)
	end}, btn2 = {title = getLang('9711886'), close = true, callBack = function ( ... )
		--穿戴
		local FTMainView = Drequire('game.formationTrain.main.FTMainView')
		local view = FTMainView:create()
		PopupViewController:addPopupInView(view, false)
	end}, title = getLang('9711885')})
	PopupViewController:addPopupView(view)
end

function FTNewSuitCell:onEnter(  )
	
end

function FTNewSuitCell:onExit(  )
	
end

return FTNewSuitCell