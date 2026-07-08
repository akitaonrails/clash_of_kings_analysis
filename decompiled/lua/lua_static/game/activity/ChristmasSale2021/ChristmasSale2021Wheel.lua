--圣诞特惠圣诞树界面
local ChristmasSale2021Wheel = class("ChristmasSale2021Wheel", cc.Layer)
local ChristmasSale2021Item = class("NCPetConTractLimitCell",cc.Node)

function ChristmasSale2021Wheel:ctor(size)
    self.ctrl = require("game.activity.ChristmasSale2021.ChristmasSale2021Ctl").getInstance()
end
function  ChristmasSale2021Wheel:create(size)
    local view = ChristmasSale2021Wheel.new(size)
    Drequire("game.activity.ChristmasSale2021.ChristmasSale2021Wheel_ui"):create(view, 0, size)
    if view:initNode() then return view end
end
function ChristmasSale2021Wheel:initNode()
    self:addAni()
    self:refreshTicket()
    self:setTicketIcon()
    self:prepareButton()
    self:refreshScoreBox()
    
    self:createItem()
    return true
end
function ChristmasSale2021Wheel:addAni()
    --烟花
    -- local yanhua =  utils.createSpine( "yanhua" ,"animation")
    -- if yanhua then
    --     self.ui.m_nodeBgAni:addChild(yanhua)
    -- end
    --粒子
    local params = {}
    params.tblParticles = {"luckyshake_snow.plist"}
    params.tblPositions = {cc.p(0,320)}
    params.isCreateNewParNode = true
    self.ui.m_nodeBgAni:addChild(createParticlesNode(params))

    self:playAni()
end
function ChristmasSale2021Wheel:createItem()
    local lightItem =  CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.ctrl.m_actId, "para2")
    self.itemCells = {}
    for i,v in ipairs(self.ctrl.lotteryInfo.goodsArray) do
        local itemCell = ChristmasSale2021Item:create()
        itemCell:setAnchorPoint(ccp(0.5,0.5))
        if itemCell then
            v.islight = string.find(lightItem,v.goodsId) ~= nil
            itemCell:refreshCell(v)
            self.ui.m_nodeAni:addChild(itemCell)
            itemCell:setPosition(self.ui["m_node"..i]:getPosition())
            table.insert(  self.itemCells,  itemCell)
        end
    end
end
function ChristmasSale2021Wheel:playAni(aniName)
    --添加动画
    if not  self.ani then
        self.ani = utils.createSpine( 'ChristmasSale2021' )
        if  self.ani then
            self.ui.m_nodeAni:removeAllChildren()
            self.ui.m_nodeAni:addChild( self.ani)
            local function animationCallBack(event)
                if  event ~= nil and  event.animation == "animation" then
                    self:playLightAni()
                end
            end
            self.ani:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
        end
    end
   
   
    if self.ani and aniName then
        self.ui.m_oneTime:setEnabled(false)
        self.ui.m_TenTimeButton:setEnabled(false)
        self.ani:setAnimation(0, aniName, false)
    end
end

function ChristmasSale2021Wheel:refreshScoreBox()
    --积分统计
    local scoreData = self.ctrl.lotteryInfo.scoreData 
    if scoreData then
        local parent = self.ui.m_nodePro
        local progressBarSize = parent:getContentSize()
        local viewWidth = progressBarSize.width
        
        local progressView =
             createACommonProgressView(
             scoreData,
             self.ctrl.lotteryInfo.score,
             function(one)
                self.ctrl:reqBoxReward(one.index)
             end,
             viewWidth
         )
        if  progressView then
             parent:removeAllChildren()
             progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
             parent:addChild(progressView)
        end
     end
 end
 
function ChristmasSale2021Wheel:setTicketIcon(  )
	local r = {
		self.ui.m_coinSpr1,
		self.ui.m_coinSpr2,
		self.ui.m_juanSpr
	}
    local itemId = self.ctrl:getTicketId()
	for i,v in ipairs(r) do
		utils.resetItemIcon(v,itemId)
	end
end

function ChristmasSale2021Wheel:prepareButton(  )
	self.ui.m_TenTimeButton.m_uiarrs = {self.ui.m_txt1,self.ui.m_txt2,self.ui.m_coinSpr1}
    self.ui.m_oneTime.m_uiarrs = {self.ui.m_txt3,self.ui.m_txt4,
    self.ui.m_coinSpr2,self.ui.m_txt5,self.ui.m_txt6}
    self.ui.m_TenTimeButton.m_uiarrs[1]:setString(getLang("9461771"))
    self.ui.m_oneTime.m_uiarrs[4]:setString(getLang("9461770"))
    self.ui.m_oneTime.m_uiarrs[5]:setString(getLang("111124"))

    local ttime = tonumber( self.ctrl.lotteryInfo.nextFreeTime) / 1000
    self.m_freeComp = utils.getFreeTimeButtonClass().create(self.ui.m_oneTime,
    	ttime,
    	1,
    	function ( coinNum )
    	self.ctrl:tryPray(coinNum,1,coinNum > 0,"ChristmasSale2021Wheel")
    end)

    self:_setButtonUseCoin(self.ui.m_TenTimeButton,true,1 * 10 )
end
function ChristmasSale2021Wheel:_setButtonUseCoin( btn,isUse,coinNum )
	local _,txt1,spr1 = unpack(btn.m_uiarrs)
	spr1:setVisible(isUse)
	txt1:setString(utils.splitNum(coinNum))
	btn.m_curCoinNum = isUse and coinNum or 0
end

function ChristmasSale2021Wheel:refreshTicket()
    --道具数量
  local num = getToolCount(self.ctrl:getTicketId())
  self.ui.m_lbItemNum:setString(num)
end
function ChristmasSale2021Wheel:onPrayResp( resp )
	if resp then
		self:refreshTicket()
		if resp.nextFreeTime then
			self.m_freeComp:setTimeStamp(tonumber( resp.nextFreeTime) / 1000)
		end
		if resp.m_prayFrom == "ChristmasSale2021Wheel" and not table.isNilOrEmpty(resp.itemArray) then
            self.result = resp
            self.resultIndex = {}
            local temp = {}
            local goodsArray = self.ctrl.lotteryInfo.goodsArray
            for _,v in ipairs(resp.itemArray) do
                local findItem,idx = table.find(goodsArray, function(cur)
                    return cur.goodsId == v.itemId
                end)
                if not table.isNilOrEmpty(findItem) and not temp[idx]then
                    table.insert( self.resultIndex, tonumber(idx))
                    temp[idx] = 1
                end
            end
            self:playAni("animation")
		end
		
		self:refreshScoreBox()
		
	end
end

function ChristmasSale2021Wheel:playLightAni()
    
    local allCanDrawNode =  self.itemCells
    local actonList = {}
    local time = 0
    local inerval1 = 0.15
    local inerval2 = 0.3

    for i,v in ipairs(allCanDrawNode) do
        local delay = cc.DelayTime:create(inerval1)
        local callBack = cc.CallFunc:create(function ()
              v:doLighting(true)
            
        end)
        time = time + inerval1
        table.insert(actonList,delay)
        table.insert(actonList,callBack)
    end
    for i,v in ipairs(self.resultIndex) do
        local delay = cc.DelayTime:create(inerval2)
        local callBack = cc.CallFunc:create(function ()
            if allCanDrawNode[v] then
                allCanDrawNode[v]:doSelected(true)
            end
        end)
        table.insert(actonList,delay)
        table.insert(actonList,callBack)
    end
    local delay = cc.DelayTime:create(1)
    local resultAction= cc.CallFunc:create(function ()
        self.ctrl:showNaFuCongra(self.result)
        self.ui.m_oneTime:setEnabled(true)
        self.ui.m_TenTimeButton:setEnabled(true)
        for i,v in ipairs(self.resultIndex ) do
            if allCanDrawNode[v] then
                allCanDrawNode[v]:doLighting(false)
                allCanDrawNode[v]:doSelected(false)
            end
            
        end
    end)
    table.insert(actonList,delay)
    table.insert(actonList,resultAction)
    self:stopAllActions()
    self:runAction( cc.Sequence:create(unpack(actonList)))
end


function ChristmasSale2021Wheel:onTenTimeClick(pSender, event)
 
   
	self.ctrl:tryPray(pSender.m_curCoinNum,10,nil,"ChristmasSale2021Wheel")
end
function ChristmasSale2021Wheel:onOneTimeClick(pSender, event)
   self.m_freeComp:onClick()
end
--彩灯
function ChristmasSale2021Wheel:onPreviewClick(pSender, event)
	local view = Drequire("commonView.RewardListShowView"):create(self:getRateData(self.ctrl.lotteryInfo.goodsArray))
	PopupViewController:addPopupView(view)
end
function ChristmasSale2021Wheel:getRateData( data )
    local function prepareData(data)
        local res = {}
        if not table.isNilOrEmpty(data) then
            local total = 0
            for i,v in ipairs(data) do
                total = total + tonumber(v.power)
            end
            for i,v in ipairs(data) do
                table.insert(res,string.format("%.4f",tonumber(v.power) / total * 100))
            end
        end 
        return res
    end
	local rate_data = self.m_rateData
	if not rate_data then
		rate_data = {titleName=getLang("102139"),btnName=getLang("101274"),rewardId=""}
		local reward = {}
		rate_data.reward = reward
		local rate_r = prepareData(data)
		for i,v in ipairs(data) do
			local t = {type='7',value={id=v.goodsId,num=v.goodsNum,rate=rate_r[i]}}
			table.insert(reward,t)
		end
		self.m_rateData = rate_data
	end
	return rate_data
end

function ChristmasSale2021Wheel:onEnter()
  
    self.ctrl:getBowlPrayEvent():add(self.onPrayResp,self)
    registerScriptObserver(self, self.refreshTicket, "ChristmasSale2021_refresh")
end

function ChristmasSale2021Wheel:onExit()
    self.ctrl:getBowlPrayEvent():remove(self.onPrayResp,self)
    unregisterScriptObserver(self, "ChristmasSale2021_refresh")
    if self.m_freeComp and self.m_freeComp:getCDComp() then
		self.m_freeComp:getCDComp():onCleanup()
	end
end


---NCPetConTractLimitCell--------------
function ChristmasSale2021Item:create()
    local view = ChristmasSale2021Item.new()
    utils.getExtendClass( "Template_ui" ):create(view,"ChristmasSale2021Item.ccbi",0,nil,true,{'onClickInfo'})
    return view
end
function ChristmasSale2021Item:refreshCell(info,idx)
    self.ui.m_lbNum:setString("x"..info.goodsNum)
    self.ui.m_nodeItem:removeAllChildren()
    local itemData = {type = info.goodsType,value = {id = info.goodsId,num = info.goodsNum}}
    LibaoCommonFunc.createRewardItemInfo(itemData, self.ui.m_nodeItem, 45, nil, nil, nil, true)
    self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    if info.islight then
        self:showPar()
    end
end
function ChristmasSale2021Item:showPar()
    for i=1,2 do
        local PaticleEff = ParticleController:call("createParticle", "Upgradegift4_"..(i-1))
        PaticleEff:setScale(0.5)
        self.ui.m_nodePar:addChild(PaticleEff)
    end
end
function ChristmasSale2021Item:onEnter()
    
end
function ChristmasSale2021Item:onExit()
    
end
function ChristmasSale2021Item:doSelected(is)
   self:setParticle(self.ui.m_nodeGuang,is)
end
function ChristmasSale2021Item:doLighting(is)
    self.ui.m_sprLiang:setVisible(is)
    if is then
        self.ui.m_sprLiang:setOpacity(0)
        self.ui.m_sprLiang:stopAllActions()
        local fadeIn = cc.FadeIn:create(0.1)
        local delay = cc.DelayTime:create(0.05)
        local callFunc = cc.CallFunc:create(function ()
            self.ui.m_sprLiang:setVisible(false)
        end)
        self.ui.m_sprLiang:runAction(cc.Sequence:create(fadeIn,delay,callFunc))
    end
    
end

function ChristmasSale2021Item:setParticle(parent,isVisible)
    if  self.par then
        self.par:setVisible(isVisible)
        return
    end
    if not isVisible then return end
    local params = {}
    params.tblParticles ={"chr_lucky_lizi1.plist","chr_lucky_lizi2.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    params.scale =1
    self.par = createParticlesNode(params)
    parent:addChild( self.par)
end


return ChristmasSale2021Wheel
