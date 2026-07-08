-- @Author: yanwei
-- @Date:   2020-06-28 11:56:15
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-20 19:37:10
-- 属性详情
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTDetailProps = class('FTDetailProps', PopupBaseView, FTIconBase)
function FTDetailProps:create( ftObj )
	local view = FTDetailProps.new()
	Drequire("game.formationTrain.main.FTDetailProps_ui"):create(view, 1)
	if view:initView(ftObj) then
		return view
	end
end

function FTDetailProps:initView( ftObj )
	self:registerTouchFuncs()
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.bagModel = self.control:getBagModel()
	self.ftObj = ftObj
	self:initTop()
	self:initProps()
	return true
end

function FTDetailProps:initTop( ... )
	-- 头部属性
	-- 属性
	self:setNormalPros({icon = self.ui.m_icon, 
					bg = self.ui.m_kuang_bg, 
					name_pos = self.ui.m_name, 
					lv = self.ui.m_nowLevel,
					ftDes = self.ui.m_fightDes,
					ft = self.ui.m_fight,
					lock = self.ui.m_sprLock}, self.ftObj)
	if not self.ftObj.lock then
		self.ui.m_btnLock:setVisible(false)
	end
	end

function FTDetailProps:initProps(  )
	local FTDetailPropsCell = Drequire('game.formationTrain.main.FTDetailPropsCell')
	local temp = cc.Node:create()
	local height = 0
	--标题
	local info = {tpe = 0, name = getLang('9712325')}
	self.ui.m_titleOwn:setString(getLang('9712325'))--9712325=当前随机属性
	--随机属性
	local extraEffect = self.ftObj.extraEffect
	local effects = self.configModel:parseEffectByObjEffect(extraEffect)
	local num = 0
	for k,v in pairs(effects) do
		num = num+1
	end
	if num == 0 then
		num = 1
	end
	local deltHeight = (4-num)*50 --移动的差值，最大50
	self.ui.m_SprOwn:setContentSize(cc.size(self.ui.m_SprOwn:getContentSize().width, num*50))
	local bgSize = self.ui.m_SprOwn:getContentSize()
	height = bgSize.height
	for i,v in pairs(effects) do
		local effectConfig = v.effectConfig
		local num = v.num
		local quality = self.configModel:getFTEffectQuality(v.effect, num)
		local name = getLang('9711929')..getLang(effectConfig.dialog)--随机
		local strValue = self.control:getValueByValueType(num, effectConfig.valuetype)
		local maxNum = effectConfig.value
		local maxStrValue = self.control:getValueByValueType(maxNum, effectConfig.valuetype)
		local contents = {'+', strValue, '(Max:', maxStrValue, ')'}
		info = {tpe = 1, name = name, value = table.concat(contents, ''), quality = quality}
		local cell = FTDetailPropsCell:create(info)
		self.ui.m_SprOwn:addChild(cell)
		height = height-cell:getContentSize().height
		cell:setPositionY(height)
		cell:setPositionX(5)
	end
	--标题
	info = {tpe = 0, name = getLang('9712326')}--9712326=可出现随机属性
	self.ui.m_nodeAll:setPositionY(self.ui.m_nodeAll:getPositionY()+deltHeight)
	self.ui.m_titleAll:setString(getLang('9712326'))
	--可出现的随机属性
	self.ui.m_SprAll:setPositionY(self.ui.m_SprAll:getPositionY()+deltHeight)
	self.ui.m_SprAll:setContentSize(cc.size(self.ui.m_SprAll:getContentSize().width, self.ui.m_SprAll:getContentSize().height+deltHeight))
	self.ui.m_nodeList:setPositionY(self.ui.m_nodeList:getPositionY()+deltHeight)
	self.ui.m_nodeList:setContentSize(cc.size(self.ui.m_nodeList:getContentSize().width, self.ui.m_nodeList:getContentSize().height+deltHeight))

	local viewSize = self.ui.m_nodeList:getContentSize();
	if not self.swDetail then
		self.swDetail = CCScrollView:create(viewSize)
	    self.swDetail:setDirection(kCCScrollViewDirectionVertical)
	    self.ui.m_nodeList:addChild(self.swDetail)
	end
	effects = self.configModel:getFTEffectByPros({group = self.ftObj.baseConfig.group, position = self.ftObj.baseConfig.position})
	height = 0
	for i,v in pairs(effects) do
		local quality = v.quality
		local name = getLang('9711929')..getLang(v.dialog)--随机
		local maxNum = v.value
		local maxStrValue = self.control:getValueByValueType(maxNum, v.valuetype)
		local contents = {'(Max:', maxStrValue, ')'}
		info = {tpe = 1, name = name, value = table.concat(contents, ''), quality = quality}
		local cell = FTDetailPropsCell:create(info)
		temp:addChild(cell)
		height = height-cell:getContentSize().height
		cell:setPositionY(height)
	end

	self.swDetail:addChild(temp)
	temp:setPositionY(-height)
	local contentSize = cc.size(viewSize.width, -height)
	self.swDetail:setContentSize(contentSize)
	self.swDetail:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function FTDetailProps:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function FTDetailProps:onTouchMoved(x, y)

end

function FTDetailProps:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function FTDetailProps:onClickLock( ... )
	-- 锁定
	local cmdManager = self.control:getCmdManager()
	local lock = tonumber(self.ftObj.lock)
	lock = (lock+1)%2
	cmdManager:reqFormationTrainLock(self.ftObj.uuid, lock)
end

function FTDetailProps:onLock( uuid )
	-- 锁定解锁
	-- 锁定或上锁
	if uuid == self.ftObj.uuid then
		self:setFTLock(self.ui.m_sprLock, self.ftObj.lock)
	end
end

function FTDetailProps:onEnter(  )
	-- body
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
end

function FTDetailProps:onExit( ... )
	-- body
	gNotifierCenter:ignore(Events.FormationTrainLock, self.onLock, self)
end

return FTDetailProps