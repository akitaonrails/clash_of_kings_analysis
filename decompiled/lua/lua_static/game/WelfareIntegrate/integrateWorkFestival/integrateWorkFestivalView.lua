local TableViewSmoker = Drequire('Editor.TableViewSmoker')
local integrateWorkFestivalView = class('integrateWorkFestivalView', cc.Layer)

function integrateWorkFestivalView:ctor(data,viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "worker_fes_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")
    utils.getExtendClass( 'Template_ui' ):create(self,'WorkFestival.ccbi',0,viewSize,true,
    {'onRateHelp','onCupClick','onTriClick','onRewardClick','onClickBtnGold','onAddClick'})
    self:initView()
end

function integrateWorkFestivalView:onCleanup()
    self:getMgrIns():getInfoEvent():remove(self.onInfoResp,self)
    self:getMgrIns():getRewardEvent():remove(self.onRwdResp,self)
    self:getMgrIns():getBuyEvent():remove(self.onBuyResp,self)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function integrateWorkFestivalView:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.integrateWorkFestival.integrateWorkFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function integrateWorkFestivalView:initView()
    self.m_tbl_h_cfg = {utils.convertToNodeCoord(self.ui.m_bottom,self.ui.m_topFlag1).y,
    utils.convertToNodeCoord(self.ui.m_bottom,self.ui.m_topFlag).y}

    self.updown_time = {0.3,0.2}
    self.m_nowIsLong = false
    self.m_bar_origin_size = self.ui.m_bar:getContentSize()
    self.ui.m_welfareLabel:setString(getLang("9800418"))


    local left_cp = utils.getExtendClass( 'arrangeHorrizenCenter' ).create(self.ui.m_leftTimeRoot)
    local s_func = self.ui.m_actEndTime.setString
    local new_s_func = function ( labelSelf, ... )
        s_func(labelSelf,...)
        left_cp:refreshLayout()
    end
    self.ui.m_actEndTime.setString = new_s_func

    self.m_cupBtns = {self.ui.m_cupBtn1,self.ui.m_cupBtn2,self.ui.m_cupBtn3}
    self.m_coinSprs = {self.ui.m_coinSpr1,self.ui.m_coinSpr2}
    self.m_arrow_group = { self.ui.m_arrow1,self.ui.m_arrow2,self.ui.m_arrow3}
    self.m_arrows = {
        {{self.ui.m_leftBtn,self.ui.m_rightBtn},utils.handler(self,self.focusArrow,1)},
        {{self.ui.m_leftBtn1,self.ui.m_rightBtn1},utils.handler(self,self.focusArrow,2)},
        {{self.ui.m_leftBtn2,self.ui.m_rightBtn2},utils.handler(self,self.focusArrow,3)}
    }


    self.m_now_p_comp = utils.getExtendClass("arrangeHorrizenCenter").create(self.ui.m_nowp_root,nil,140)
    self.m_parsRoot = {
        self.ui.m_parNode1,self.ui.m_parNode2,self.ui.m_parNode3,
    }

    local parPath = "DragonSkill_1"
    self.m_pars = {}
    for _,v in ipairs(self.m_parsRoot) do
        local particle = ParticleController:call("createParticle", parPath)
        v:addChild(particle)
        particle:setPosition(cc.p(0.1, 0.1))
        particle:setContentSize(CCSize(9999, 9999))
        particle:setVisible(false)
        table.insert(self.m_pars,particle)
    end

    self:toggleArrowGroup(1)

    self.m_redLineComp = utils.getExtendClass( 'redLine', true ):create(self.m_redline1,{self.ui.m_coinSpr2,self.ui.m_oldPrice})
    self.ui.m_tribtn:setRotation(180)

    self:setCupClick(false)
    local tblview = tolua.cast(self.ui.m_contentTable, "cc.TableView")
    local ts = cc.size(tblview:getViewSize().width,self.m_tbl_h_cfg[1])
    tblview:setViewSize(ts)
    tblview:setContentSize(ts)

    self.ui.m_tblbg:setPositionY(self.m_tbl_h_cfg[1])

    self:initTableView()

    self:initParticle()

    self:getMgrIns():getInfoEvent():add(self.onInfoResp,self)
    self:getMgrIns():getRewardEvent():add(self.onRwdResp,self)
    self:getMgrIns():getBuyEvent():add(self.onBuyResp,self)
    registerScriptObserver(self, self.onPayment, MSG_TOOL_CHANGE)

    self:getMgrIns():requestInfo()
    return true
end

function integrateWorkFestivalView:toggleArrowGroup( index )
    for i,v in ipairs(self.m_arrow_group) do
        v:setVisible(i == index)
    end
end

function integrateWorkFestivalView:onRwdResp( tbl )
    self:refreshRwdBox()
end

function integrateWorkFestivalView:refreshRwdBox(  )
    self.m_canReward = self:getMgrIns():canReward(self.m_data)
    local is_last_box_open = self.m_data.rewardLv == '-1' and self.m_data.curPro == self.m_data.maxPro
    self.ui.m_boxIcon:setSpriteFrame(utils.getSafeSpriteFrame(is_last_box_open and "common11baoxiangkaijin.png" or "common11baoxiangjin.png"))
    self.ui.m_boxLvlTxt:setString(string.format('lv. %s',self.m_canReward and self.m_data.rewardLv or self.m_data.lv ))
    self.ui.m_particle:setVisible(self.m_canReward)
end

function integrateWorkFestivalView:onBuyResp(  )
    if self.m_last_rwd == self.m_cur_rwd and self.m_last_group == self.m_cur_group then
        self.m_last_rwd = nil
        self.m_last_group = nil
        self:refreshBuyTimes(self.m_cur_group,self.m_cur_rwd)
    end
end

function integrateWorkFestivalView:onInfoResp( tbl )
    if not tbl.taskList then
        return
    end

    self.m_data = tbl

    self.ui.m_discountTxt:setString(string.join('','-',tbl.discount , "%"))
    local curPro = tonumber(tbl.curPro)
    local maxPro = tonumber(tbl.maxPro)
    local cur_p = math.numInRange(curPro, 0, maxPro)
    local pro = math.numInRange(cur_p / maxPro,0,1)
    local tw = pro * self.m_bar_origin_size.width
    self.ui.m_bar:setPreferredSize(cc.size(tw,self.m_bar_origin_size.height))
    local is_max_lvl = self.m_data.curPro == self.m_data.maxPro
    
    self.ui.m_proTxt:setString(is_max_lvl and '(Max)' or string.format("%s/%s",cur_p,maxPro))

    self.ui.m_curLvlTxt:setString(getLang("5000031",'.' .. tbl.lv))
    self:refreshRwdBox()

    local cd_comp = self.m_cd_comp
    if not cd_comp then
        cd_comp = utils.attachCDForLabel(self.ui.m_actEndTime,tonumber(tbl.endTime)/1000,{{func=function ( )
            PopupViewController:call("removeAllPopupView")
        end}},1,nil,"164056",{noCallWhenDuration0=false})
        self.m_cd_comp = cd_comp
    else
        cd_comp:reset(tonumber(tbl.endTime)/1000)
    end



    self:getConfitionFunc():unSetConditionSlot(1)
    local rewards = self:getRewardIds()

	self:getRewardRequester():startReqIds(rewards)
    self:getConfitionFunc():startCall(function (  )
        self:createRewards()
    end)

    self:setTableViewDataSource("m_contentTable",tbl.taskList)
    self.m_stretchComp = utils.getExtendClass("stretchTableview",true):create(self.ui.m_contentTable)
end

function integrateWorkFestivalView:getRewardIds( data )
    data = data or self.m_data
    local res = {}
    if not table.isNilOrEmpty( data.mall_data and data.mall_data.goods ) then
        for _,v in ipairs(data.mall_data.goods) do
            table.insertUnique(res,v.reward,function ( cur )
                return cur == v.reward
            end)
        end
    end
    return res
end

function integrateWorkFestivalView:createRewards(  )
    if self.m_reward_node_arr then
        return
    end

    self:setCupClick(true)
    self.m_reward_node_arr = {}

    local tbl = self.m_rewardBack
    local rewards = self:getRewardIds()

    local r = {}
    for i=1,3 do
        table.insert(r,table.findAll(self.m_data.mall_data.goods,function(cur)
            return tonumber( cur.group) == i
        end))
    end

    for index,v in ipairs(r) do
        -- local index = tonumber(v.group)
        self.m_reward_node_arr[index] = self.m_reward_node_arr[index] or {}

        for i,v1 in ipairs(v) do
            local rd = table.find(tbl,function ( cur )
                return cur.id == v1.reward
            end)
            if rd then
                local max_len = 410
                local r_len = math.min( #rd.data * 88,max_len)
                local multi_node = utils.getMultiRewardNode(rd.data,{r_len,"icon_kuang.png",
                74,90,1,{cc.c3b(255, 255, 255),18},6 })
                self.ui.m_rewardRoot:addChild(multi_node)
                multi_node:setPositionX( (max_len - r_len)/2 )
                self.m_reward_node_arr[index][i] = multi_node
            end
        end
    end

    self.m_arrowBtnComps = {}
    for i,v in ipairs(self.m_arrows) do
        table.insert(self.m_arrowBtnComps,utils.getExtendClass("arrowBtn",true):create(v[1],#self.m_reward_node_arr[i],v[2]))
    end
    self:toggleReward(1)
    self:setBuyBtn(1,1)
end

function integrateWorkFestivalView:toggleReward( index )
    if table.isNilOrEmpty(self.m_reward_node_arr) then
        return
    end

    self:toggleArrowGroup(index)
    for i,v in ipairs(self.m_reward_node_arr) do
        local f = i == index
        for _,v1 in ipairs(v) do
            v1:setVisible(f)
        end
    end
    if not table.isNilOrEmpty(self.m_arrowBtnComps) and self.m_arrowBtnComps[index] then
        self.m_arrowBtnComps[index]:recall_last()
    end

    for i,v in ipairs(self.m_pars) do
        v:setVisible(i == index)
    end
end

function integrateWorkFestivalView:findReward( group,foucus_i )
    local goods = self.m_data.mall_data and self.m_data.mall_data.goods
    if table.isNilOrEmpty(goods) then
        return
    end
    local res = table.findAll(goods,function(cur)
        return tonumber( cur.group ) == group
    end)
    if table.isNilOrEmpty(res) then
        return
    end

    return res[foucus_i]
end

function integrateWorkFestivalView:setBuyBtn( group,foucus_i )
    local rwd = self:findReward(group,foucus_i)
    if not rwd then
        return
    end

    self.m_cur_group = group
    self.m_cur_rwd = rwd
    local currComp = utils.getExtendClass("currencyComponent"):create(nil,rwd.currType,rwd.currId)
    local icon = currComp:getIcon()
    for _,v in ipairs(self.m_coinSprs) do
        v:setSpriteFrame(utils.getSafeSpriteFrame(icon))
    end

    local discount = (100 - tonumber(self.m_data.mall_data.discount)) / 100
    local now_price = math.ceil( tonumber(rwd.price) * discount )
    rwd.now_price = now_price
    self.ui.m_oldPrice:setString(rwd.price)
    self.ui.m_nowPrice:setString(tostring(now_price))
    self.ui.m_nowPrice:setColor(currComp:hasEnoughCurrency(now_price) and cc.c3b(255,255,255) or cc.c3b(255,0,0) )
    self.m_now_p_comp:refreshLayout()
    self.ui.m_myhaveTxt:setString(getLang("9800419",currComp:getName(),currComp:getNum()))

    self:refreshBuyTimes(group, rwd)
end

function integrateWorkFestivalView:refreshBuyTimes( group, rwd )
    local times = self:findMaxTimeOfGroup(group)
    local is_limit = times ~= '-1'
    self.ui.m_limittxtbg:setVisible(rwd.remain ~= '-1')
    self.ui.m_limitTxt:setVisible(is_limit)

    self.ui.m_limitTxt:setString(getLang("9800414",self:findBuyTimeOfGroup(group),times))
    self.ui.m_limitTag:setString(getLang("9800417",rwd.remain or ''))
    self.ui.m_btnGold:setEnabled(rwd.canBuy == '1')
end

function integrateWorkFestivalView:findBuyTimeOfGroup( group )
    group = tostring(group)
    return self.m_data and self.m_data.mall_data and self.m_data.mall_data.buyTimes[group]
end

function integrateWorkFestivalView:findMaxTimeOfGroup( group )
    group = tostring(group)
    return self.m_data and self.m_data.mall_data and self.m_data.mall_data.maxTimes[group]
end

function integrateWorkFestivalView:toggleTableview( toLong )
    if self.m_toggling then
        return
    end
    if self.m_nowIsLong == toLong then
        return
    end

    self.m_nowIsLong = toLong
    self.m_toggling = true
    self.ui.m_contentTable:setTouchEnabled(false)


    local th = toLong and self.m_tbl_h_cfg[2] or self.m_tbl_h_cfg[1]
    local dst_pos = toLong and cc.p(0,0) or cc.p(0,self.m_tbl_h_cfg[1] - self.m_tbl_h_cfg[2])
    local uptime,downtime = unpack(self.updown_time)
    -- 从短变长
    if toLong then
        self.m_stretchComp:setHeight(th)
        self.ui.m_contentTable:runAction(cc.Sequence:create(cc.MoveTo:create(uptime,dst_pos),cc.CallFunc:create(function (  )
            self.ui.m_contentTable:setTouchEnabled(true)
            self.m_toggling = false
        end) ))

        self.ui.m_tblbg:runAction(cc.Sequence:create(cc.MoveTo:create(uptime,cc.p(0,self.m_tbl_h_cfg[2])),cc.CallFunc:create(function (  )
            self.ui.m_tribtn:setRotation(0)
        end) ))
    else
        self.ui.m_contentTable:runAction(cc.Sequence:create(cc.MoveTo:create(downtime,dst_pos),cc.CallFunc:create(function (  )
            self.m_stretchComp:setHeight(th)
            self.ui.m_contentTable:setTouchEnabled(true)
            self.m_toggling = false
        end) ))

        self.ui.m_tblbg:runAction(cc.Sequence:create(cc.MoveTo:create(downtime,cc.p(0,self.m_tbl_h_cfg[1])),cc.CallFunc:create(function (  )
            self.ui.m_tribtn:setRotation(180)
        end) ))
    end
end

function integrateWorkFestivalView:getConfitionFunc(  )
    local condFunc = self.m_condFunc
    if not condFunc then
        condFunc = utils.getExtendClass("conditionFunc",true):create({false})
        self:addChild(condFunc)
        self.m_condFunc = condFunc
    end
    return condFunc
end

function integrateWorkFestivalView:initTableView()
    TableViewSmoker:createView(self.ui,
        'm_contentTable', 
        "game.WelfareIntegrate.integrateWorkFestival.integrateWorkFestivalCell", 
        cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        1, 'WorkFestivalCell')
end

function integrateWorkFestivalView:setTableViewDataSource(tvName, data)
    TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function integrateWorkFestivalView:onRateHelp( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end

    utils.showHelp( getLang('9800412'),getLang('9711730') )
end

function integrateWorkFestivalView:getRewardRequester(  )
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function integrateWorkFestivalView:setCupClick( isEnable )
    for _,v in ipairs(self.m_cupBtns) do
        v:setTouchEnabled(isEnable)
    end
    self.ui.m_redline1:setVisible(isEnable)
end

function integrateWorkFestivalView:onGetRewardDetailBack( data,fromType )
    local info_data = self.m_data
    local taskArray = info_data and info_data.taskArray
    if not table.isNilOrEmpty(taskArray) then
        for _,v in ipairs(data) do
            local find_info = table.findAll(taskArray,function ( cur )
                return cur.taskReward == v.id
            end)
            if not table.isNilOrEmpty(find_info) then
                for _,v1 in ipairs(find_info) do
                    v1.reward_data = v.data
                end
            end
        end
    end

    self.m_rewardBack = data
    self:getConfitionFunc():setConditionSlot(1)
end

function integrateWorkFestivalView:onCupClick( pSender )
    local _,index = table.find(self.m_cupBtns,function ( cur )
        return cur == pSender
    end)

    if index then
        self:toggleReward(index)
    end
end

function integrateWorkFestivalView:onTriClick( pSender )
    if utils.delayClickBtn(pSender,0.2) then
        return
    end
    local t = not not not self.m_nowIsLong
    self:toggleTableview(t)
end

function integrateWorkFestivalView:onRewardClick( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end
    
    if table.isNilOrEmpty(self.m_data) then
        return
    end

    if not self.m_canReward then
        return
    end

    self:getMgrIns():requestReward(tonumber( self.m_data.rewardLv) )
end

function integrateWorkFestivalView:focusArrow( index,focus_i )
    local tg = self.m_reward_node_arr[index]
    for i,v in ipairs(tg) do
        v:setVisible(i == focus_i)
        if i == focus_i then
            self:setBuyBtn(index,focus_i)
        end
    end
end

function integrateWorkFestivalView:onClickBtnGold( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end

    if not self.m_cur_rwd then
        return
    end

    self.m_last_rwd = self.m_cur_rwd
    self.m_last_group = self.m_cur_group
    local rwd = self.m_cur_rwd
    local curcomp = utils.getExtendClass('currencyComponent'):create(nil,rwd.currType,rwd.currId)
    
    if not curcomp:hasEnoughCurrency(tonumber(rwd.now_price)) then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
        PopupViewController:call("addPopupView", view)
		return
    end
    

    local y_view = utils.getExtendClass("cusYesNoDialog",true).create(getLang("107527"),
    getLang("9800415",curcomp:getName(), rwd.now_price),function (  )
        self:getMgrIns():buyShopItem(self.m_cur_rwd.id)
    end,{
        {order=2,title=getLang("101274")},
        {order=1,title=getLang("132313")}
    })
    PopupViewController:addPopupView(y_view)
end

function integrateWorkFestivalView:onPayment(  )
    self:runAction(utils.getDelayAction(1,function ( )
        local rwd = self.m_cur_rwd
        if rwd then
            local currComp = utils.getExtendClass("currencyComponent"):create(nil,rwd.currType,rwd.currId)
            self.ui.m_nowPrice:setColor(currComp:hasEnoughCurrency(tonumber(rwd.now_price)) and cc.c3b(255,255,255) or cc.c3b(255,0,0) )
            self.ui.m_myhaveTxt:setString(getLang("9800419",currComp:getName(),currComp:getNum()))
        end
    end))
end

function integrateWorkFestivalView:onAddClick( pSender )
    local good_1 = self.m_data.mall_data and self.m_data.mall_data.goods and self.m_data.mall_data.goods[1]
    if table.isNilOrEmpty(good_1) then
        return
    end
    if good_1.currType == '2' then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
        PopupViewController:call("addPopupView", view)
    else
        if not good_1.currId then
            return
        end
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(good_1.currId))
    end
end

function integrateWorkFestivalView:initParticle( )
    self.ui.m_particle:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}
    for k,v in pairs(particles) do
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            self.ui.m_particle:addChild(particle)
        end
    end

    self.ui.m_particle:setVisible(false)
end

return integrateWorkFestivalView