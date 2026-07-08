-- @Author: yanwei
-- @Date:   2020-01-03 15:16:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-05 16:24:55
-- 阵法主界面底部 阵法详情 阵法培养
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTChangeView = Drequire('game.formationTrain.main.FTChangeView')
local FTMainOneProsNode = class("FTMainOneProsNode",cc.Node, FTIconBase)

function FTMainOneProsNode:create(bottomSize)
    local node = FTMainOneProsNode.new()
    Drequire("game.formationTrain.main.FTMainOneProsNode_ui"):create(node,0, bottomSize)
	if node:initView() then
		return node
	end
end

function FTMainOneProsNode:initView(  )
	--适配
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_bottomD, NODEPOS_X.BOTTOM)
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_bottomT, NODEPOS_X.BOTTOM)
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeList, NODEPOS_X.CENTER)

	self._idx = 1 --标记选中哪一个标签
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.bagModel = self.control:getBagModel()
	return true
end

function FTMainOneProsNode:refreshView( pageData, ftObj )
	self.pageData = pageData
	self.ftObj = ftObj
	self.pageState = self.bagModel:getPageStateByIdx(ftObj.page)
	self:updateUI()
end

function FTMainOneProsNode:checkPageState(  )
	-- 检查阵法页的状态
	if self.pageState == 1 then
		--9700221=该阵法正在使用中
		LuaController:flyHint("", "", getLang('9700221'))
		return false
	end
	return true
end

function FTMainOneProsNode:updateUI(  )
	if self._idx == 1 then
		self:updateDetail()
		self.ui.m_btnDetail:setEnabled(false)
		self.ui.m_btnTrain:setEnabled(true)
		self.ui.m_nodeDetail:setVisible(true)
		self.ui.m_nodeTrain:setVisible(false)
	else
		self:updateTrain()
		self.ui.m_btnDetail:setEnabled(true)
		self.ui.m_btnTrain:setEnabled(false)
		self.ui.m_nodeDetail:setVisible(false)
		self.ui.m_nodeTrain:setVisible(true)
	end
end

function FTMainOneProsNode:updateDetail(  )
	--刷新阵法详情
	if not self.swDetail then
		self:createSWDetail()
	end
	local height = self:freshProsNode()

	local viewSize = self.swDetail:getViewSize()
	local contentSize = cc.size(viewSize.width, -height)
	self.swDetail:setContentSize(contentSize)
	self.ui.m_nodeContent:setPosition(ccp(viewSize.width/2, -height))
	self.swDetail:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function FTMainOneProsNode:createSWDetail(  )
	--创建详情的滑动
	local viewSize = self.ui.m_nodeList:getContentSize();
	self.swDetail = CCScrollView:create(viewSize)
    self.swDetail:setDirection(kCCScrollViewDirectionVertical)
    self.swDetail:setPosition(cc.size(viewSize.width/2, viewSize.height/2))
    self.ui.m_nodeList:addChild(self.swDetail)
    --change parent
    self.ui.m_nodeContent:retain()
    self.ui.m_nodeContent:removeFromParent()
    self.swDetail:addChild(self.ui.m_nodeContent)
    self.ui.m_nodeContent:release()
end

function FTMainOneProsNode:showParticle(node)
    local params = {}
    params.parNode = node
    params.isClearBeforeAdd = true
    params.tblParticles = {"sp_Extraction_4"}
    params.tblPositions= {cc.p(0,0)}
    createParticles(params)
end

function FTMainOneProsNode:freshProsNode(  )
	--头像
	self:setNormalPros({icon = self.ui.m_iconD, 
					bg = self.ui.m_kuang_bgD, 
					name_pos = self.ui.m_nameD, 
					lv = self.ui.m_nowLevelD,
					ftDes = self.ui.m_fightDesD,
					ft = self.ui.m_fightD,
					lock = self.ui.m_sprLockD}, self.ftObj)
	--详细属性属性
	local prosNodeName = 'ProsNodeDetail'
	self.ui.m_nodeContent:removeChildByName(prosNodeName)
	local prosNode = self:creatProsAndComb(self.ftObj, {
		pros = {delay = 20, posx2 = 400, marquee = true, progress = true}, 
		comb = {pageData = self.pageData, delay = 20 ,width = 560}})
	prosNode:setName(prosNodeName)
	self.ui.m_nodeContent:addChild(prosNode)
	local posY = -90 - prosNode:getContentSize().height
	prosNode:setPositionY(posY)
	prosNode:setPositionX(-280)

	return posY
end

function FTMainOneProsNode:createPro(tpe, v1, v2, c)
	-- tpe类型 1标题，2内容; v1,v2 label的值； c label的颜色
	local node = CCNode:create()
	node:setAnchorPoint(ccp(0.5, 1))
	local nodeSize = cc.size(640, 30)
	node:setContentSize(nodeSize)
	local fontSize = 16
	if tpe == 2 then
		fontSize = 20
	end
	local lbl1 = CCLabel:createWithSystemFont(v1, "Helvetica", fontSize)
	lbl1:setAnchorPoint(ccp(0, 0.5))
	lbl1:setColor(c)
	node:addChild(lbl1)
	lbl1:setPosition(ccp(100, nodeSize.height/2))

	local lbl2 = CCLabel:createWithSystemFont(v2, "Helvetica", fontSize)
	lbl2:setAnchorPoint(ccp(0.5, 0.5))
	lbl2:setColor(c)
	node:addChild(lbl2)
	lbl2:setPosition(ccp(nodeSize.width/2+100, nodeSize.height/2))
	return node
end

function FTMainOneProsNode:updateTrain( isLevel )
	if not self.swTrain then
		self:createSWTrain()
	end
	local height = self:freshTrainNode()
	
	local viewSize = self.swTrain:getViewSize()
	local contentSize = cc.size(viewSize.width, -height)
	self.swTrain:setContentSize(contentSize)
	self.ui.m_nodeTrainContent:setPosition(ccp(viewSize.width/2, -height))
	self.swTrain:setContentOffset(ccp(0, viewSize.height - contentSize.height));

	self:updateTool(isLevel)
end

function FTMainOneProsNode:createSWTrain(  )
	--创建详情的滑动
	local viewSize = self.ui.m_nodeList2:getContentSize();
	self.swTrain = CCScrollView:create(viewSize)
    self.swTrain:setDirection(kCCScrollViewDirectionVertical)
    self.swTrain:setPosition(cc.size(viewSize.width/2, viewSize.height/2))
    self.ui.m_nodeList2:addChild(self.swTrain)
    --change parent
    self.ui.m_nodeTrainContent:retain()
    self.ui.m_nodeTrainContent:removeFromParent()
    self.swTrain:addChild(self.ui.m_nodeTrainContent)
    self.ui.m_nodeTrainContent:release()
end

function FTMainOneProsNode:freshTrainNode(  )
	-- 属性
	self:setNormalPros({icon = self.ui.m_icon, 
					bg = self.ui.m_kuang_bg, 
					name_pos = self.ui.m_name, 
					lv = self.ui.m_nowLevel,
					lock = self.ui.m_sprLock}, self.ftObj)
	--套装属性
	local constAttrNodeName = 'ConstAttrNodeDetail'
	self.ui.m_nodeTrainContent:removeChildByName(constAttrNodeName)
	local constAttrNode = self:createFTConstPros(self.ftObj, 
		{delay = 10, posx1 = -30, posx2 = 235, posx3 = 430, marquee = true, width = 260})
	constAttrNode:setName(constAttrNodeName)
	self.ui.m_nodeTrainContent:addChild(constAttrNode)
	local posY = -145 - constAttrNode:getContentSize().height
	constAttrNode:setPositionY(posY)
	constAttrNode:setPositionX(-250)
	posY = posY - 160
	self.ui.m_nodeOption:setPositionY(-65 + posY)
	
	return posY
end

function FTMainOneProsNode:updateTool( isLevel )
	--材料
	local idx = 1
	for i = 1,2 do
		self.ui['m_nodeNeed'..i]:setVisible(false)
	end
	self.items = self.configModel:parselvUpItems(self.ftObj.lvUpItems)
	for i,v in ipairs(self.items) do
		local node = self.ui['m_nodeNeed'..i]
		if not node then
			break
		end
		node:setVisible(true)
		local itemId = tonumber(v.item)
		local needNum = v.num
		local tinfo = ToolController:call("getToolInfoByIdForLua", itemId)
        if tinfo then
            local iconName = tinfo:getProperty("icon")..".png"
            local currentNum = tinfo:call("getCNT")
            local name = tinfo:call("getName")
            local pic = CCLoadSprite:createSprite(iconName)
            local isEnough = false
	        if currentNum >= needNum then
	            isEnough = true
	        end
	        self.ui['m_name'..idx]:setString(name)
	        self.ui['m_num'..idx]:setString(table.concat({currentNum, '/', needNum}, ''))
	        CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 50, true) 
        	self.ui['m_sprNode'..idx]:addChild(pic)
        	if isEnough then
		        self.ui['m_OKSpr'..idx]:setVisible(true)
		        self.ui['m_NOSpr'..idx]:setVisible(false)
		        self.ui['m_num'..idx]:setColor(cc.c3b(4,150,8))        
		    else
		        self.ui['m_NOSpr'..idx]:setVisible(true)
		        self.ui['m_OKSpr'..idx]:setVisible(false)
		        self.ui['m_num'..idx]:setColor(cc.c3b(255,237,220))
		    end

		    if isLevel then
		    	self:showParticle(self.ui['m_particleNode'..idx])
		    end
        end
		idx = idx+1
	end
end

function FTMainOneProsNode:checkLevelEnough(  )
	-- 判断升级材料是否足够
	for i,v in ipairs(self.items) do
		local itemId = tonumber(v.item)
		local needNum = v.num
		local tinfo = ToolController:call("getToolInfoByIdForLua", itemId)
        if tinfo then
            local currentNum = tinfo:call("getCNT")
	        if currentNum < needNum then
	            return false
	        end
        end
	end
	return true
end

function FTMainOneProsNode:onClickDetail(  )
	--点击阵法详情
	self._idx = 1
	self:updateUI()
end

function FTMainOneProsNode:onClickTrain(  )
	--点击阵法培养
	self._idx = 2
	self:updateUI()
end

function FTMainOneProsNode:onClickLock( ... )
	-- 锁定
	local cmdManager = self.control:getCmdManager()
	local lock = tonumber(self.ftObj.lock)
	lock = (lock+1)%2
	cmdManager:reqFormationTrainLock(self.ftObj.uuid, lock)
end

function FTMainOneProsNode:onClickGet1(  )
	--升级需要的材料1
	local info = self.items[1]
	if info then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(info.item)
		if view then
			PopupViewController:call("addPopupView", view)
	    end
	end
end

function FTMainOneProsNode:onClickGet2(  )
	--升级需要的材料2
	local info = self.items[2]
	if info then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(info.item)
		if view then
			PopupViewController:call("addPopupView", view)
	    end
	end
end

function FTMainOneProsNode:onClickHerit(  )
	--传承
	if not self.control:canMerge(self.ftObj) then
		return;
	end

	--如果上个没合成完，继续上次的传承
	if not self.control:checkLastMerge() then
		local view = FTChangeView:create(self.ftObj, 'merge')
		PopupViewController:addPopupInView(view)
	end
end

function FTMainOneProsNode:onClickLevelUp(  )
	--升级
	if not self:checkPageState() then
		return
	end
	--到达最大等级
	if  string.isNilOrEmpty(self.ftObj.nextEffect) then
		CCCommonUtilsForLua:call("flyHint", "", "", _lang("169843"))--169843=已达最大等级
		return
	end
	--判断材料
	if not self:checkLevelEnough() then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
		return
	end

	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainUpgrade(self.ftObj.uuid)
end

function FTMainOneProsNode:onClickUnLoad(  )
	--卸下
	if not self:checkPageState() then
		return
	end
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainDismount(self.ftObj.uuid)
end

function FTMainOneProsNode:onClickChange(  )
	--更换
	if not self:checkPageState() then
		return
	end
	local view = FTChangeView:create(self.ftObj, 'change')
	PopupViewController:addPopupInView(view)
end

function FTMainOneProsNode:onClickClose(  )
		gNotifierCenter:trigger(Events.FTMainShowBottom, 'FTMainTotalProsNode')
end	

function FTMainOneProsNode:onClickReset( ... )
	-- 重置  9711937=是否确定还原此阵法？还原将返还100%的阵法升级材料
	local dialog = YesNoDialog:call("showYesDialog", getLang('9711937'),false,cc.CallFunc:create(function() 
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainReset(self.ftObj.uuid)
	end ), false)
	
end

function FTMainOneProsNode:onUpgrage(  )
	-- 升级完成
	self:updateTrain(true)
	self.ui.m_particleHead:stopAllActions()
    local delay = cc.DelayTime:create(0.65)
    local func = cc.CallFunc:create(function ( ... )
    	self.ui.m_particleHead:removeAllChildren()
    	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    	local plistPath = rootPath.."skinparticle/"
    	for index = 1,8 do
            local particle = ParticleController:call("createParticleForLua", plistPath..'fangzhenlp_'..index)
            if particle then
                self.ui.m_particleHead:addChild(particle)
            end
        end
    end)
    local seq = cc.Sequence:create(delay,func)
    self.ui.m_particleHead:runAction(seq)
end

function FTMainOneProsNode:onLock( uuid )
	-- 锁定或上锁
	if uuid == self.ftObj.uuid and self:isVisible() then
		if self.ui.m_nodeDetail:isVisible() then
			self:setFTLock(self.ui.m_sprLockD, self.ftObj.lock)
		else
			self:setFTLock(self.ui.m_sprLock, self.ftObj.lock)
		end
	end
end

function FTMainOneProsNode:onReset( goods, ball )
	-- 重置
	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)

	self:updateTrain()
end

function FTMainOneProsNode:onEnter()
	gNotifierCenter:listen(Events.FormationTrainUpgrage, self.onUpgrage, self)--升级
	gNotifierCenter:listen(Events.FormationTrainLock, self.onLock, self)--锁定
	gNotifierCenter:listen(Events.FormationTrainReset, self.onReset, self)--重置
end

function FTMainOneProsNode:onExit()
	gNotifierCenter:ignore(Events.FormationTrainUpgrage, self.onUpgrage, self)
	gNotifierCenter:ignore(Events.FormationTrainLock, self.onLock, self)
	gNotifierCenter:ignore(Events.FormationTrainReset, self.onReset, self)--重置
end

return FTMainOneProsNode
