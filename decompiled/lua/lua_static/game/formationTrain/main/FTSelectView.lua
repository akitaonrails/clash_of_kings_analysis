-- @Author: yanwei
-- @Date:   2020-01-15 15:00:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-16 11:03:42
-- 传承之后的选择界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTPositionItem = Drequire('game.formationTrain.main.FTPositionItem')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTSelectView = class('FTSelectView',PopupBaseView,FTIconBase)
FTSelectView.__index = FTSelectView

function FTSelectView:create( leftObj, rightObj, merge )
	local view = FTSelectView.new()
	Drequire("game.formationTrain.main.FTSelectView_ui"):create(view,1)
	if view:initView(leftObj, rightObj, merge) then
		return view
	end
end

function FTSelectView:initView( leftObj, rightObj, merge )
	--适配
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)
	
	self.firstObj = leftObj
	self.secondObj = rightObj
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.selectPos = 3 --选择的item坐标
	self.maxQuality = 1 --三个中最好的品质
	self.posItems = {} --阵法
	self.merge = merge
	local _richDesc = IFHyperlinkText:call("create", getLang("9712269"), cc.size(420, 0), true)
	_richDesc:setAnchorPoint(cc.p(0.5, 1))
	self.ui.m_richLabelNode:addChild(_richDesc)
	self:initPositionItems()

	return true
end

function FTSelectView:initPositionItems( ... )
	-- 初始化阵法
	for i=1,3 do
		local item = FTPositionItem:create(i,true)
		local parent = self.ui['m_sprItem'..i]
		local size = parent:getContentSize()
		parent:addChild(item)
		item:setPosition(ccp(size.width/2, size.height/2))
		item:setNamePos(ccp(0, -80))
		item:setVisible(false)
		self.posItems[i] = item		
	end
	self.posItems[self.selectPos]:setBGLight(true)
end

function FTSelectView:updatePositionItems(  )
	-- 刷新
	for i=1,3 do
		local item = self.posItems[i]
		item:setVisible(true)
		item:refreshItem(self.ftObjs[i])
		self:setNormalPros({name = self.ui["m_itemName"..i]}, self.ftObjs[i])
		self.ui["m_itemBGNode"..i]:removeAllChildren()
		local quality = self.ftObjs[i].baseConfig.quality
		local bgPath = 'ft_list_panel'..tonumber(quality-1)..'.png'		
		local sprBG = utils.getSafeSprite(bgPath,"BG_danse06.png")
		sprBG:setTag(1)
		self.ui["m_itemBGNode"..i]:addChild(sprBG)

		local quality = tonumber(self.ftObjs[i].baseConfig.quality)
		if quality>self.maxQuality then
			self.maxQuality = quality
		end
	end
	self.posItems[self.selectPos]:setBGLight(true)
	self:updateDetail()
end

function FTSelectView:onClickDone(  )
	-- 点击确认
	local ftObj = self.ftObjs[self.selectPos]
	local quality = tonumber(ftObj.baseConfig.quality)
	if quality<self.maxQuality then
		--选择品质弱的给个提醒
		local dialog = getLang('9712316')--9712316=此阵法品质非最高品质，是否确认选择？
		local dialogView = YesNoDialog:call("showYesDialog", dialog,false,cc.CallFunc:create(function() 
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainChoose(self.selectPos)
		end ), false)
	else
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainChoose(self.selectPos)
	end
end

function FTSelectView:onClickItem( idx )
	-- 选中某一个Item
	if self.selectPos == idx then
		return
	end
	self.posItems[self.selectPos]:setBGLight(false)
	self.selectPos = idx
	self.posItems[self.selectPos]:setBGLight(true)
	--刷新属性
	self:updateDetail()
end

function FTSelectView:onBeginMerge( data )
	-- 收到发起
	--[[
		third = '41942200'  ,--合成出的basicId
		thirdEffect = '1013_1014;10',--  合成那个阵法球的固定属性
		newEffect = '1011_1012;10|1013_1014;10'  --合成那个阵法球的随机属性
		cPower(int) 合成的那个阵法球的战斗力
	]]
	self.thirdObj = {
		basicId = data.third, 
		thisEffect = data.thirdEffect, 
		extraEffect = data.newEffect, 
		lv = 1, 
		power = data.cPower or 0,
	}
	self.bagModel:setBaseConfig(self.thirdObj)
	self.ftObjs = {self.firstObj, self.secondObj, self.thirdObj}
	self:updatePositionItems()
	self:checkCanSharePng()
end

function FTSelectView:checkCanSharePng()
	--抽到金色品质才显示分享按钮
	if atoi(self.thirdObj.baseConfig.quality) < 5 then
		return
	end
	if isShieldShareBtn() then return end
	local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    local canShare = gameShareCtl:checkCanShareByKey("array_synthesis")
    if not canShare then
        return
    end
    local params = {
        sceneKey = "array_synthesis",
        spriteName = "gameSceneShare_BTN.png",
        buttonSize = cc.size(96,33),
        position = ccp(200,45)
    }
    gameShareCtl:addShareButtonOnNode(self.ui.m_nodeBottom,params)
end

function FTSelectView:onChooseFT( data )
	-- 收到选择
	local curFtObj = self.bagModel:chooseFtObj(self.firstObj, self.secondObj, data.ball)
	self:createBurnAni(curFtObj)	
end

function FTSelectView:onEnter(  )
	UIComponent:call("hideReturnBtn")
	gNotifierCenter:listen(Events.FTPositionItemSelect, self.onClickItem, self) --选择某一个Item
	gNotifierCenter:listen(Events.FormationTrainMerge, self.onBeginMerge, self) --发起合成
	gNotifierCenter:listen(Events.FormationTrainChoose, self.onChooseFT, self) --选择合成
	if self.merge then
		self:onBeginMerge(self.merge)
	else
		local cmdManager = self.control:getCmdManager()
		cmdManager:reqFormationTrainMerge(self.firstObj.uuid, self.secondObj.uuid)
	end
end

function FTSelectView:onExit(  )
	gNotifierCenter:ignore(Events.FTPositionItemSelect, self.onClickItem, self)
	gNotifierCenter:ignore(Events.FormationTrainMerge, self.onBeginMerge, self)
	gNotifierCenter:ignore(Events.FormationTrainChoose, self.onChooseFT, self)
end

function FTSelectView:freshProsNode(  )
	--头像
	self:setNormalPros({icon = self.ui.m_iconD, 
					bg = self.ui.m_kuang_bgD, 
					name_pos = self.ui.m_nameD, 
					lv = self.ui.m_nowLevelD,
					ftDes = self.ui.m_fightDesD,
					ft = self.ui.m_fightD,
					lock = self.ui.m_sprLockD}, 
					self.ftObjs[self.selectPos])
	--详细属性属性
	local prosNodeName = 'ProsNodeDetail'
	self.ui.m_nodeContent:removeChildByName(prosNodeName)
	local prosNode = self:createFTPros(self.ftObjs[self.selectPos], {font = 20,delay = 20, posx2 = 400, marquee = true})
	prosNode:setName(prosNodeName)
	self.ui.m_nodeContent:addChild(prosNode)
	local posY = -90 - prosNode:getContentSize().height
	prosNode:setPositionY(posY)
	prosNode:setPositionX(-280)

	return posY
end

function FTSelectView:updateDetail(  )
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

function FTSelectView:createSWDetail(  )
	--创建详情的滑动
	local viewSize = self.ui.m_nodeCenter:getContentSize()
	self.swDetail = CCScrollView:create(viewSize)
    self.swDetail:setDirection(kCCScrollViewDirectionVertical)
    self.swDetail:setPosition(cc.size(viewSize.width/2, viewSize.height/2))
    self.ui.m_nodeCenter:addChild(self.swDetail)
    --change parent
    self.ui.m_nodeContent:retain()
    self.ui.m_nodeContent:removeFromParent()
    self.swDetail:addChild(self.ui.m_nodeContent)
    self.ui.m_nodeContent:release()
end

function FTSelectView:createBurnAni( curFtObj )
	local FadeTime = 1.3 --淡出时间长
	--动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_formation_burn.atlas" 
	local skin_json = rootPath .. "sk_formation_burn.json"
	if not cc.FileUtils:getInstance():isFileExist(skin_file) 
		or not cc.FileUtils:getInstance():isFileExist(skin_json) then
			PopupViewController:call("goBackPopupView")
			return
		end
	local function addAni(pNode,pos)
		pNode:removeChildByTag(57)
		local spine = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if spine then
        	spine:setToSetupPose()
        	spine:setTag(57)
			spine:setAnimation(0, "animation", false)
			spine:setPosition(ccp(20,0))
            pNode:addChild(spine)
		end
		local bg = self.ui["m_itemBGNode"..pos]:getChildByTag(1)
		if bg then
			local fadeout = cc.FadeOut:create(FadeTime)
			bg:runAction(fadeout)
		end		
		local _out = cc.FadeOut:create(FadeTime)
		self.ui["m_sprItem"..pos]:runAction(_out)
	end
	
	local func1 = cc.CallFunc:create(function()
		for i=1,3 do
			if i ~= self.selectPos then
				addAni(self.posItems[i],i)
				self.posItems[i]:fadeOut(FadeTime)					
			end
		end
	end)
	local delay = cc.DelayTime:create(FadeTime)
	local func2 = cc.CallFunc:create(function (  )
		PopupViewController:call("removePopupView", self)
		local view = Drequire('game.formationTrain.main.FTChangeView'):create(curFtObj, 'merge')
		PopupViewController:addPopupInView(view)
	end)
	self.ui.m_baseNode:stopAllActions()
	self.ui.m_baseNode:runAction(cc.Sequence:create(func1,delay,func2))
end

return FTSelectView