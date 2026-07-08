-- @Author: tangwen
-- @Desc:   钻石拼多多 礼包界面
-- @Note:   None

local LibaoGroupBuyLibaoView = class('LibaoGroupBuyLibaoView', PopupBaseView)

local LibaoViewSupper = Drequire("game.LiBao.LibaoCommonView_V1")
local LibaoGroupBuyLibaoViewImpl = class('LibaoGroupBuyLibaoViewImpl',LibaoViewSupper)

function LibaoGroupBuyLibaoViewImpl:pre_create( param,uiIns,libaoList,lot_data )
    LibaoViewSupper.pre_create(self,param,uiIns,libaoList)
    self.m_lot_data = lot_data
    self.m_down_nodeccb:setVisible( false )
    self.m_titleLabel:setVisible(false)
    self.m_upDesLabel:setVisible(false)

    local dx = 140
    local btn_config = {
    	{"BTN_huanganniu.png",cc.size(180,50),22,getLang( '9900329' ),handler(self,self.onJoinGroup),cc.p(320 - dx ,40)},
    	{"BTN_lvanniu.png",cc.size(180,50),22,getLang( '9900330' ),handler(self,self.onCreateGroup),cc.p(320 + dx,40)},
    }

    self.m_attach_btns = {}
    for _,v in ipairs(btn_config) do
    	local btn = utils.makeControlBtn( {v[1],v[2],v[3],v[4]}, v[5] )
        btn:setPosition( v[6] )
        btn.m_oriPos = v[6]
        self:addChild(btn)
        table.insert(self.m_attach_btns,btn)
    end

    local t_desc = Drequire("game.LiBao.GroupBuy.LibaoGroupBuyDesc"):create()
    t_desc:setPositionY( 18 )
    t_desc:setTitle(getLang('9900328'))
    self.m_downBaseNode:addChild(t_desc)

    self.m_disCountNode:setCascadeOpacityEnabled(true)
    self.m_disCountNode:setOpacity( 0 )

    self.m_baseInfoNode:setVisible( false )
    self.m_upBuyNode:setVisible( false )
    if self.m_limitBuyNode then
    	self.m_limitBuyNode:setVisible( false )
    end

    self.m_titleBg:setVisible(false)

    local d_node = self.m_downBaseNode
    local tn = cc.Node:create()
    d_node:addChild(tn)
    tn:setPosition(cc.p(-320,0))

    local pClass = Drequire("utils.arrangeHorrizenCenter")
    self.m_adaptCenterCp = pClass.create(tn,6,640,2)
    
    local descTxt = cc.LabelTTF:create(getLang('9900373'), "Helvetica", 20)
    tn:addChild(descTxt)

    local currency = utils.getExtendClass('currencyComponent'):create(nil,lot_data.currType,lot_data.currId)
    local coin_spr = utils.getSafeSprite(currency:getIcon(),'blankFrame.png')
    tn:addChild(coin_spr)
    coin_spr:setScale(0.5)

    local numTxt = cc.LabelTTF:create(utils.splitNum(lot_data.currNum), "Helvetica", 20)
    tn:addChild(numTxt)
    self.m_adaptCenterCp:refreshLayout()

    self:refreshHadJoin()
    
    return self
end

function LibaoGroupBuyLibaoViewImpl:refreshHadJoin()
    local lot_data = self.m_lot_data
    local had_I_join = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance():isSelfJoinThisGroup(lot_data.itemId)
    
    self.m_attach_btns[2]:setVisible(not had_I_join)
    self.m_attach_btns[1]:setPositionX(had_I_join and 320 or self.m_attach_btns[1].m_oriPos.x)
    CCCommonUtilsForLua:setButtonTitle(self.m_attach_btns[1], getLang(had_I_join and "9900367" or "9900329"))
end

function LibaoGroupBuyLibaoViewImpl:setTitleSprite( sp_name )
    self.m_titleSpr:setSpriteFrame(utils.getSafeSpriteFrame(sp_name .. ".png",'blankFrame.png'))
end

function LibaoGroupBuyLibaoViewImpl:onJoinGroup( pSender )

    local uiIns = self.m_uiIns
    local cur_libao = uiIns:getCurLibao()
    if not cur_libao then
        return
    end

    local itemId = cur_libao.itemId
    local mgrIns = uiIns:getMgrIns()

    -- uiIns:closeSelf()
    local t_view = mgrIns:showPddView(itemId,'join')
end

function LibaoGroupBuyLibaoViewImpl:onCreateGroup( pSender )

    local uiIns = self.m_uiIns
    local cur_libao = uiIns:getCurLibao()
    if not cur_libao then
        return
    end

    local mgrIns = uiIns:getMgrIns()

    if mgrIns:isSelfJoinThisGroup(cur_libao.itemId) then
        return self:onJoinGroup()
    end

    local currency = utils.getExtendClass('currencyComponent'):create(nil,cur_libao.currType,cur_libao.currId)
    if not currency:hasEnoughCurrency(tonumber(cur_libao.currNum)) then
        utils.tryBuyDiamond()
        return
    end

    local cb = function (  )
        local itemId = cur_libao.itemId
        -- uiIns:closeSelf()
        local t_view = mgrIns:showPddView(itemId,"create")
    end
    
    local y_view = utils.getExtendClass("cusYesNoDialog",true).create(getLang("107527"),
    getLang("9900340",cur_libao.currNum),cb,{
        {order=2,title=getLang("9900330")},
        {order=1,title=getLang("9900241")}
    })
    PopupViewController:addPopupView(y_view)
end

function LibaoGroupBuyLibaoViewImpl:create( param,uiIns,libaoList,lot_data )
    return self:pre_create(param,uiIns,libaoList,lot_data)
end

function LibaoGroupBuyLibaoViewImpl:applyLiBaoBgBtnLocalization(  )
end

function LibaoGroupBuyLibaoViewImpl:updateLibaoCountInfo(  )
end

function LibaoGroupBuyLibaoViewImpl:refreshLimitBuy(  )
end

function LibaoGroupBuyLibaoViewImpl:refreshGroupTab(  )
end

function LibaoGroupBuyLibaoViewImpl:handleDiamondBuyButton(  )
end

function LibaoGroupBuyLibaoViewImpl:hanldeGuidHnad(  )
end

function LibaoGroupBuyLibaoView:ctor(data)
    -- CCLoadSprite:call('loadDynamicResourceByName', 'xxx_face')
    local viewSize = nil
    utils.getExtendClass( 'Template_ui' ):create(self,'PddEntryView.ccbi',0,viewSize,true,{'onBuyButtonClick'})
    self:initView(data)
end

function LibaoGroupBuyLibaoView:onEnter()
    UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang('9900327'))
end

function LibaoGroupBuyLibaoView:onExit()
end

function LibaoGroupBuyLibaoView:onCleanup()
    self:getMgrIns():getInfoEvent():remove(self.onInfoResp,self)
end

function LibaoGroupBuyLibaoView:closeSelf(  )
    PopupViewController:call('removePopupView', self)
end

function LibaoGroupBuyLibaoView:initView(data)
	data = data or self:getMgrIns():getCurData()
	self.m_data = data

	local rewardIdList = {}
	for _,v in ipairs(data.lotBuyArray) do
		table.insert(rewardIdList,v.rewardId)
    end
    
    self.m_condiFunc = utils.getExtendClass('conditionFunc',true):create({false})
    self:addChild(self.m_condiFunc)

	local switch_num = self:setSwitch()

	if rewardIdList and self:getRewardRequester() and self:getRewardRequester().startReqIds then
        self:getRewardRequester():startReqIds(rewardIdList)
    end

    local diamondCurrency = utils.getExtendClass('diamondCurrency',true):create(self:getMgrIns():getDiamondChangeEvent())
    diamondCurrency:setPosition(cc.p(601,-50))
    self.ui.m_maintitleNode:addChild(diamondCurrency)

    local btn_config = {
    	{"icon_wenhao.png",cc.size(40,40),22,'',handler(self,self.onClicpHelp),cc.p(583,-206),self.ui.m_maintitleNode,1.5},
    }

    for i,v in ipairs(btn_config) do
    	local btn = utils.makeControlBtn( {v[1],v[2],v[3],v[4]}, v[5] )
        btn:setPosition( v[6] )
        v[7]:addChild(btn)
        btn:setScale(v[8])
    end

    utils.attachBackFrom(self,self:getMgrIns():getActId())
    self:getMgrIns():getInfoEvent():add(self.onInfoResp,self)
end

function LibaoGroupBuyLibaoView:onInfoResp( tbl )
    for k,v in pairs(self.m_libaoNodeArr) do
        v:refreshHadJoin()
    end
end

function LibaoGroupBuyLibaoView:onClicpHelp( pSender )
    utils.showHelp( getLang('9900374'),getLang('182132') )
end

function LibaoGroupBuyLibaoView:makeLibaoNode( modify_param, lot_data )
    local libao_data = clone(self:getMgrIns():getLibaoTemplate())
    if not table.isNilOrEmpty(modify_param) then
        for k,v in pairs(modify_param) do
            libao_data[k] = v
        end
    end
	local params = {itemData=libao_data,viewSize=self.ui.m_infoList:getContentSize(),index=12,showType=1}
    local libao_node = LibaoGroupBuyLibaoViewImpl.new():create(params,self,nil,lot_data)
	-- self.ui.m_infoList:addChild(libao_node)
	return libao_node
end

function LibaoGroupBuyLibaoView:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoGroupBuyLibaoView:setSwitch(  )
    local touchGroup = self.m_touchGroup
    if not touchGroup then
    	local switchR2 = self.ui.m_switchRoot
        local names = self:getMgrIns():getSwitchNames()
        self.m_switch_content = {}
        for i=1,#names do
        	local tn = cc.Node:create()
        	self.ui.m_infoList:addChild(tn)
        	table.insert(self.m_switch_content,tn)
        end

        local sw = self.ui.nodeccb:getContentSize().width
        local bw = sw / #names
        
        touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}},handler(self,self.toggleIdx))
        switchR2:addChild(touchGroup)
        local ts = switchR2:getContentSize(  )
        touchGroup:setPosition( cc.p(ts.width/2,ts.height/2) )
        self.m_touchGroup = touchGroup

        return #names
    end
end

function LibaoGroupBuyLibaoView:toggleIdx( idx )
    self.m_curIdx = idx

    for i,v in ipairs(self.m_switch_content) do
        v:setVisible( i == idx )
        v:setLocalZOrder(i == idx and 1 or 0)
    end

    self.m_libaoNodeArr = self.m_libaoNodeArr or {}
    local libaoNode = self.m_libaoNodeArr[idx]
    if not libaoNode then
        if self.m_reward_data then
            self:makeSwitchContent(idx)
        else
            self.m_condiFunc:startCall(utils.handler(self,self.makeSwitchContent,idx))
        end
    end
end

function LibaoGroupBuyLibaoView:makeSwitchContent( idx )
    local rwd_data = self:idx2Reward(idx)
    local r = {}
    local e = {}
    for _,v in ipairs(rwd_data.data) do
        local t = CCCommonUtilsForLua:isEquip(v.value.id) and e or r
        table.insert(t,string.join(';',v.value.id,v.value.num))
    end
    local modify_par = {
        item = not table.isNilOrEmpty(r) and table.concat( r, "|") or nil,
        equipment = not table.isNilOrEmpty(e) and table.concat( e, "|") or nil,
    }

    local lotBuyArray = self.m_data and self.m_data.lotBuyArray
    local itemId = lotBuyArray[idx].itemId
    local lotData = self:getMgrIns():getLotDataByItemId(itemId)
    local libaoNode = self:makeLibaoNode(modify_par,lotBuyArray[idx])
    if not string.isNilOrEmpty(lotData.addPic) then
        libaoNode:setTitleSprite(lotData.addPic)
    end
    self.m_switch_content[idx]:addChild(libaoNode)
    self.m_libaoNodeArr[idx] = libaoNode
    return libaoNode
end

function LibaoGroupBuyLibaoView:idx2Reward( idx )
    local lotBuyArray = self.m_data and self.m_data.lotBuyArray
    if not table.isNilOrEmpty(lotBuyArray) then
        local rwdId = lotBuyArray[idx].rewardId
        if self.m_reward_data then
            local find_info = table.find(self.m_reward_data,function ( cur )
                return cur.id == rwdId
            end)
            if find_info then
                return find_info
            end
        end
    end
end

function LibaoGroupBuyLibaoView:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoGroupBuyLibaoView:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function LibaoGroupBuyLibaoView:onGetRewardDetailBack(data,fromType)
    if table.isNilOrEmpty(data) then
    	return 
    end
    
    self.m_reward_data = data
    self.m_condiFunc:setConditionSlot(1)
end

function LibaoGroupBuyLibaoView:getCurLibao(  )
    local idx = self.m_curIdx
    local lotBuyArray = self.m_data and self.m_data.lotBuyArray
    if idx and lotBuyArray then
        return lotBuyArray[idx]
    end
end

return LibaoGroupBuyLibaoView