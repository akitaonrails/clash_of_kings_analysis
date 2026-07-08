-- @Author: yanwei
-- @Date: 2020-11-26 14:38:46
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-26 14:40:51
--阵法详情
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewDetailView = class('FTNewDetailView', PopupBaseView, FTIconBase)
function FTNewDetailView:create( ftObj, params )
	local view = FTNewDetailView.new()
	Drequire("game.formationTrain.new.main.FTNewDetailView_ui"):create(view, 1)
	if view:initView(ftObj, params) then
		return view
	end
end

function FTNewDetailView:initView( ftObj, params )
	self:registerTouchFuncs()

	self.ftObj = ftObj
	params = params or {}
	self.params = params
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	--属性
	self:initPros()
	--标题
	if params.title then
		self.ui.m_titleLabel:setString(params.title)
	end
	--适配按钮 btn是数组 close 是否关闭
	--{btns = {{title = 'title', callBack = function, close = true}}}
    local btns = params.btns
    if btns then
        for i,v in ipairs(btns) do
            self.ui['m_btn'..i]:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui['m_btn'..i], v.title)
        end
        if #btns == 3  then
			--缩小按钮摆一排
			for i,v in ipairs(btns) do
				self.ui['m_btn'..i]:setPreferredSize(cc.size(160, 56))
				self.ui['m_btn'..i]:setPosition(cc.p(-200+(i-1)*200, 0))
			end
        end
    end
	return true
end

function FTNewDetailView:showArrow( dataList)
	-- 显示左右切换的箭头
	self.dataList = {}--列表
	self.idx = 1 --当前下标
	local _idx = 0
	for i,v in ipairs(dataList) do
		if v.uuid then
			--一维数组
			_idx = _idx+1
			table.insert(self.dataList, v)
			if v.uuid == self.ftObj.uuid then
				self.idx = _idx
			end
		else
			--二维数组
			for i2,v2 in ipairs(v) do
				_idx = _idx+1
				table.insert(self.dataList, v2)
				if v2.uuid == self.ftObj.uuid then
					self.idx = _idx
				end
			end
		end
	end
	self.ui.m_nodeArrow:setVisible(true)
	self:checkArrow()
end

function FTNewDetailView:checkArrow( flush )
	-- 点击后的判断
	self.ui.m_btnRight:setVisible(self.idx<#self.dataList)
	self.ui.m_btnLeft:setVisible(self.idx>1)
	if flush then
		self.ftObj = self.dataList[self.idx]
		self:initPros()
	end
end

function FTNewDetailView:initPros(  )
	-- 属性
	self:setNormalPros({icon = self.ui.m_icon, 
					bg = self.ui.m_kuang_bg, 
					name_pos = self.ui.m_name, 
					lv = self.ui.m_nowLevel,
					ftDes = self.ui.m_fightDes,
					ft = self.ui.m_fight,
					lock = self.ui.m_sprLock,
					bind = self.ui.m_lblBind,
					collect = self.ui.m_sprCollect,
				}, self.ftObj)
	if not self.ftObj.lock then
		self.ui.m_btnLock:setVisible(false)
	end
	--详细属性
	local viewSize = self.ui.m_nodeList:getContentSize();
	if not self.swDetail then
		self.swDetail = CCScrollView:create(viewSize)
	    self.swDetail:setDirection(kCCScrollViewDirectionVertical)
	    self.ui.m_nodeList:addChild(self.swDetail)
	end
    local prosNode = self:creatProsAndComb(self.ftObj,{
		pros = {delay = 20, posx2 = 400, marquee = true, progress = true}, 
		comb = {delay = 20 ,width = 520}})
    local contentSize = cc.size(viewSize.width, prosNode:getContentSize().height)
    prosNode:setContentSize(contentSize)
    self.swDetail:setContentSize(contentSize)
    self.swDetail:getContainer():removeChildByName('prosNode')
    self.swDetail:addChild(prosNode)
    prosNode:setName('prosNode')
    self.swDetail:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function FTNewDetailView:setButtonStateByIdx(idx, state)
	-- 设置按钮状态
	if self.ui['m_btn'..idx] then
		self.ui['m_btn'..idx]:setEnabled(state)
	end
end

function FTNewDetailView:onClickButton( pSender )
    -- 按钮
    local tag = pSender:getTag()
    local config = self.params.btns[tag]
    if config then
        if config.callBack then
            config.callBack(self.ftObj)
            if config.close then
                self:call("closeSelf")
            end
        else
            self:call("closeSelf")
        end
    end
end

function FTNewDetailView:onClickLock( ... )
	-- 锁定
	local cmdManager = self.control:getCmdManager()
	local lock = tonumber(self.ftObj.lock)
	lock = (lock+1)%2
	cmdManager:reqFormationTrainLock(self.ftObj.uuid, lock)
end

function FTNewDetailView:onClickCollect()
	local cmdManager = self.control:getCmdManager()
	local collect = tonumber(self.ftObj.collect) or 0
	collect = (collect+1)%2
	cmdManager:reqFormationTrainCollect(self.ftObj.uuid, collect)
end

function FTNewDetailView:onClickLeft(  )
	-- 点击左箭头
	self.idx = self.idx-1
	self:checkArrow(true)
end

function FTNewDetailView:onClickRight(  )
	-- 点击右箭头
	self.idx = self.idx+1
	self:checkArrow(true)
end

function FTNewDetailView:onClickDetail(  )
	-- 点击属性详情
	local view = Drequire('game.formationTrain.main.FTDetailProps'):create(self.ftObj)
	PopupViewController:addPopupView(view)
end

function FTNewDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function FTNewDetailView:onTouchMoved(x, y)
	
end

function FTNewDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function FTNewDetailView:onLock( uuid )
	-- 锁定解锁
	-- 锁定或上锁
	if uuid == self.ftObj.uuid then
		self:setFTLock(self.ui.m_sprLock, self.ftObj.lock)
	end
end

function FTNewDetailView:onBreak()
    -- 分解
    self:call("closeSelf")
end

function FTNewDetailView:onCollect(uuid)
	-- 收藏
	if uuid == self.ftObj.uuid then
		self:setFTCollect(self.ui.m_sprCollect, self.ftObj.collect)
	end
end

function FTNewDetailView:onEnter( ... )
    gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
	gNotifierCenter:listen(Events.FormationTrainBreak, self.onBreak, self)
	gNotifierCenter:listen(Events.FormationTrainCollect, self.onCollect, self)--收藏
end

function FTNewDetailView:onExit( ... )
	gNotifierCenter:ignoreScope(self)
end

return FTNewDetailView