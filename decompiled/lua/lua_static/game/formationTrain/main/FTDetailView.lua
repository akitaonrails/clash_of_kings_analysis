-- @Author: yanwei
-- @Date:   2020-01-19 16:45:43
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-09 11:30:21
-- 阵法详情
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTDetailView = class('FTDetailView', PopupBaseView, FTIconBase)
function FTDetailView:create( ftObj, params )
	local view = FTDetailView.new()
	Drequire("game.formationTrain.main.FTDetailView_ui"):create(view, 1)
	if view:initView(ftObj, params) then
		return view
	end
end

function FTDetailView:initView( ftObj, params )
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
	--适配按钮 btn1是OK按钮  btn2是cancel按钮 close 是否关闭
	--{btn1 = {title = 'title', callBack = function, close = true}}
	if params.btn1 and params.btn2 then
		self:setBtnType(params.btn1, 'm_btnOk')
		self:setBtnType(params.btn2, 'm_btnCancel')
	elseif (not params.btn1) and not (params.btn2) then
		self.ui.m_nodeBtn:setVisible(false)
	elseif params.btn1 then
		self.ui.m_btnCancel:setVisible(false)
		self.ui.m_btnOk:setPositionX(0)
		self:setBtnType(params.btn1, 'm_btnOk')
	elseif params.btn2 then
		self.ui.m_btnOk:setVisible(false)
		self.ui.m_btnCancel:setPositionX(0)
		self:setBtnType(params.btn2, 'm_btnCancel')
	end
	return true
end

function FTDetailView:showArrow( dataList)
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

function FTDetailView:checkArrow( flush )
	-- 点击后的判断
	self.ui.m_btnRight:setVisible(self.idx<#self.dataList)
	self.ui.m_btnLeft:setVisible(self.idx>1)
	if flush then
		self.ftObj = self.dataList[self.idx]
		self:initPros()
	end
end

function FTDetailView:setBtnType( config, btnName )
	-- 设置btn信息
	local title = config.title
	CCCommonUtilsForLua:setButtonTitle(self.ui[btnName], title)
	if btnName == 'm_btnOk' then
		self.okCall = config.callBack
		self.btnConfig = config
	else
		self.cancelCall = config.callBack
		self.btnConfig = config
	end
end

function FTDetailView:initPros(  )
	-- 属性
	self:setNormalPros({icon = self.ui.m_icon, 
					bg = self.ui.m_kuang_bg, 
					name_pos = self.ui.m_name, 
					lv = self.ui.m_nowLevel,
					ftDes = self.ui.m_fightDes,
					ft = self.ui.m_fight,
					lock = self.ui.m_sprLock,
					bind = self.ui.m_lblBind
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

function FTDetailView:onClickOK(  )
	-- 点击确定
	if self.okCall then
		self.okCall(self.ftObj)
		if self.btnConfig.close then
			self:call("closeSelf")
		end
	else
		self:call("closeSelf")
	end
end

function FTDetailView:onClickCancel(  )
	-- 点击取消
	if self.cancelCall then
		self.cancelCall(self.ftObj)
		if self.btnConfig.close then
			self:call("closeSelf")
		end
	else
		self:call("closeSelf")
	end
end

function FTDetailView:onClickLock( ... )
	-- 锁定
	local cmdManager = self.control:getCmdManager()
	local lock = tonumber(self.ftObj.lock)
	lock = (lock+1)%2
	cmdManager:reqFormationTrainLock(self.ftObj.uuid, lock)
end

function FTDetailView:onClickLeft(  )
	-- 点击左箭头
	self.idx = self.idx-1
	self:checkArrow(true)
end

function FTDetailView:onClickRight(  )
	-- 点击右箭头
	self.idx = self.idx+1
	self:checkArrow(true)
end

function FTDetailView:onClickDetail(  )
	-- 点击属性详情
	local view = Drequire('game.formationTrain.main.FTDetailProps'):create(self.ftObj)
	PopupViewController:addPopupView(view)
end

function FTDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function FTDetailView:onTouchMoved(x, y)
	
end

function FTDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function FTDetailView:onLock( uuid )
	-- 锁定解锁
	-- 锁定或上锁
	if uuid == self.ftObj.uuid then
		self:setFTLock(self.ui.m_sprLock, self.ftObj.lock)
	end
end

function FTDetailView:onEnter( ... )
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
end

function FTDetailView:onExit( ... )
	gNotifierCenter:ignore(Events.FormationTrainLock, self.onLock, self)
end

return FTDetailView