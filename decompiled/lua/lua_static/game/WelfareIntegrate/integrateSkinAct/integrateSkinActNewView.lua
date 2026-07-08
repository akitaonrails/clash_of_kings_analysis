--为了不影响老的integrateSkinActView，复制的integrateSkinActView，进行修改
local TableViewSmoker = Drequire('Editor.TableViewSmoker')
local integrateSkinActNewView = class('integrateSkinActNewView', PopupBaseView)

local libaoViewSuper = Drequire("game.LiBao.LibaoPusher.LibaoPusherLibaoPart")
local libaoView = class("skinActView",libaoViewSuper)

function libaoView:create( libaoIds,ui_ins,cell_off_y )  
    local view = libaoView.new()
    view.m_libaoIds = libaoIds
    view.m_actViewIns = ui_ins
    view._ui_offy = cell_off_y
    local realSize =  ui_ins:getContentSize()
   -- ui_ins:getContentSize()
    
   
     local offest = GlobalDataCtr.isOpenCokPayment() and 30 or 100
     -- GlobalDataCtr.isOpenCokPayment() and 40 or 100
     local isPad = CCCommonUtilsForLua:isIosAndroidPad()

    view.viewSize = cc.size(realSize.width,realSize.height - offest)
    local topLine = ui_ins.ui.m_topLine

    self:getMgrIns():accessToplineWorldPosition(ui_ins.ui.m_libaoRoot:convertToWorldSpace(cc.p(topLine:getPosition())))
    view:getCreateCellEvent():add(view.onCellCreate,view)
    if view:initView() == false then
        return nil
    end
    
    view:postInitView()
    view:handleTouched()
   
    if view.m_FirstSign then
        view.m_FirstSign:setVisible(false)
    end
    return view
end

function libaoView:handleTouched(  )
    self:call("setViewSwallowTouch", false)

    local tbl_view = self.m_tableView
    local old_func = tbl_view.onTouchBegan
    local new_func = function ( tblview,x,y )
        local f = old_func(tblview,x,y)
        if f then
            return y < 870
        end

        return f
    end

    tbl_view.onTouchBegan = new_func
    tbl_view.param.cellTouchedEvent = nil
end

function libaoView:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function libaoView:getLibaoViewPath(  )
    return "game.WelfareIntegrate.integrateSkinAct.integrateSkinActLibaoCell"
end

function libaoView:onCellCreate( cell_node,fromType )
    -- cell_node:setPositionY(-2000)
    cell_node.m_percentNode:setVisible(false)
    -- cell_node.m_baseInfoNode:setVisible(false)
    -- m_exItemBg
    -- cell_node.m_exItemBg:setVisible(false)
    cell_node.m_desLabel:setVisible(false)
    cell_node.m_baseInfoNode.m_basey = cell_node.m_baseInfoNode.m_basey or cell_node.m_baseInfoNode:getPositionY()
   -- cell_node.m_baseInfoNode:setPositionY( cell_node.m_baseInfoNode.m_basey + 65)
    local tab_node = cell_node:getChildByTag(cell_node.m_tabTag_)
    if tab_node then
        tab_node:setPositionY(tab_node:getPositionY()-30)
    end

    if fromType == "refresh" then
        return
    end
    cell_node.m_titleBg:setVisible(false)
    cell_node.m_upDesLabel:setVisible(false)
    cell_node.m_downBaseNode:setVisible(false)
    cell_node.m_down_nodeccb:setPositionY(cell_node.m_down_nodeccb:getPositionY()-35)
   
    --cell_node.m_limitBuyNode:setPositionY( cell_node.m_limitBuyNode:getPositionY() + 60)
    local offest = GlobalDataCtr.isOpenCokPayment() and 85 or 20
    local title_label = cell_node.m_titleLabel
    title_label:setScale(0.7)
    title_label:setPositionY(title_label:getPositionY() - offest )
    title_label:setLocalZOrder(title_label:getLocalZOrder()+1)
    utils.attachBgToLabel(title_label)
    
end

function libaoView:onCleanup(  )
    self:getCreateCellEvent():remove(self.onCellCreate,self)
    local _ = libaoViewSuper.onCleanup and libaoViewSuper.onCleanup(self)
end

function libaoView:refreshLibao( libaoData,pageIndex )
    libaoViewSuper.refreshLibao( self,libaoData,pageIndex )
    self:resetActViewData()
end

function libaoView:reinitView()
    libaoViewSuper.reinitView(self)
    self:resetActViewData()
end

function libaoView:resetActViewData()
    local tblView = self.m_tableView
    local tblViewCell1 = tblView:getContainer():getChildren()[1]
    self.m_actViewIns.m_cell_uis = {tblViewCell1.m_baseInfoNode,tblViewCell1.m_titleLabel}
    local avatar_tbls = tblViewCell1.m_avatar_tbls
    self.m_actViewIns.m_avatar_face = avatar_tbls and avatar_tbls[1]
    self.m_actViewIns.m_nowpreviewIdx = 1
end

function integrateSkinActNewView:ctor(data,viewSize)
  Dprint("")
end

function integrateSkinActNewView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "Skin_act_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Skin_act_hall_face")
    
    local view = integrateSkinActNewView.new()
    if GlobalDataCtr.isOpenCokPayment() then
       
        local winSize =  GlobalDataCtr.getContentSizeByCokPayment(view)
        local path = "game.WelfareIntegrate.integrateSkinAct.integrateSkinActNewView_ui"
        local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")
    else 
        utils.getExtendClass( 'Template_ui' ):create(view,'integrateSkinActNewView1.ccbi',1,nil,true,{'onRateHelp',"onClickHall"})
    end 
   

   -- utils.getExtendClass( 'Template_ui' ):create(self,'integrateSkinActNewView.ccbi',1,nil,true,{'onRateHelp',"onClickHall"})
    view:initView()
    return view
end 
function integrateSkinActNewView:onEnter()
    self.ui.m_titleTxt:setString(self:getMgrIns():getObjName())
    registerScriptObserver(self, self.doAction, "integrateSkinHall_close")
end

function integrateSkinActNewView:onExit()
    unregisterScriptObserver(self,  "integrateSkinHall_close")
end

function integrateSkinActNewView:onpreviewIconTouch(touchNode)
    if not touchNode then
        return
    end
    local inner = self.m_preview_node:getContainer()
    if not inner then
        return
    end
    local all_chs = inner:getChildren()
    if table.isNilOrEmpty(all_chs) then
        return
    end
    local pa = touchNode:getParent()
    if not pa then
        return
    end

    local find_idx = table.findVar(all_chs,pa)
    if not find_idx then
        return
    end

    if self.m_nowpreviewIdx == find_idx then
        return
    end
    self.m_nowpreviewIdx = find_idx

    local find_info = self.m_pre_reward_info[find_idx]
    if not find_info or not find_info.s_name then
        return
    end
    self.curItemId = find_info.value.id

    local tbls = {
        find_info.s_name,
        "360","280","0.75","100","280"
    }

    local faceNode = self.m_avatar_face.facenode
    if nil == faceNode.setItemId then
        return
    end
    faceNode:setItemId(find_info.value.id)
    faceNode:resetFace(tbls[1],tbls)
    if faceNode:getIsNameplateFunc() == true then
        local animationObj = faceNode:getAnimationObj()
        animationObj:setPosition(cc.p(-50,100))
        animationObj:setScaleX(1.4)
        animationObj:setScaleY(1.4)
    end

    --城堡读取礼包配置
    if string.find(find_info.s_name,"_out") then
        local para6 = self.m_exchangeList[find_idx].para6
        if not string.isNilOrEmpty(para6) then
            local para6_tbl = string.split(para6, ',') 
            if para6_tbl[2] then
                faceNode:setPositionX(tonumber(para6_tbl[2]))
            end
            if para6_tbl[3] then
                faceNode:setPositionY(tonumber(para6_tbl[3]))
            end
            if para6_tbl[4] then
                faceNode:setScale(tonumber(para6_tbl[4]))
            end
        end
    else
        faceNode:setPositionX(tonumber(tbls[2]))
        faceNode:setPositionY(tonumber(tbls[3])-100)
        faceNode:setScale(tonumber(tbls[4]))
    end
    
    self.m_cell_uis[1]:setVisible(find_idx == 1)
    self.m_cell_uis[2]:setString(find_info.t_name)
end

function integrateSkinActNewView:onCleanup()
    self:getMgrIns():getInfoEvent():remove(self.onInfoResp,self)
    self:getShopMgrIns():getShopItemDataBackEvent():remove(self.onGoodsBack,self)
    self:getTouchPreviewEv():remove(self.onpreviewIconTouch,self)
    if self.m_shopNode then
        self.m_shopNode:onCleanup()
    end
    require("game.LiBao.ModifyLibaoMgrV1").getInstance():getReadyBuyEvent():remove(self.readyToBuy,self)
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():remove(self.onPaymentBack,self)
    -- unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    ToolController:getUseItemEvent():remove(self.refreshTool,self)
  
end

function integrateSkinActNewView:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end



function integrateSkinActNewView:getShopMgrIns(  )
    return require("game.WelfareIntegrate.integrateSkinAct.integrateSkinShopMgr").getInstance()
end

function integrateSkinActNewView:initView()
    self.m_nowpreviewIdx = 1
    -- self.ui.m_actEndTime:setLocalZOrder(1)
    -- utils.attachBgToLabel(self.ui.m_actEndTime)
   

    self.ui.m_shopDesc:setString(getLang("9461399"))
    
    local speType = "284" 
    local exchangeList = LiBaoController.getInstance():getExchangeListByShowType(speType)
    if table.isNilOrEmpty(exchangeList) then
        LuaController:flyHint("","",getLang('5600250'))
        return
    end
    local libao_ids = table.filterKey(exchangeList,"id")

    if GlobalDataCtr.isOpenCokPayment() then 
        self.m_switch_pos = {cc.p(0,-110),cc.p(0,50)}
    else 
        self.m_switch_pos = {cc.p(0,-160),cc.p(0,0)}
    end 
   
    local tn = libaoView:create(libao_ids,self,self.m_switch_pos[1].y)
    self.ui.m_libaoRoot:addChild(tn)

    local tblView = tn.m_tableView
    local tblViewCell1 = tblView:getContainer():getChildren()[1]
  
    self.m_cell_uis = {tblViewCell1.m_baseInfoNode,tblViewCell1.m_titleLabel}
    local avatar_tbls = tblViewCell1.m_avatar_tbls
    self.m_avatar_face = avatar_tbls and avatar_tbls[1]
    -- self.m_avatar_statusId = AvatarController:getInstance():getStatusIdByCfgName(self.m_avatar_face.facetbl[1])
    self.m_avatar_statusId = AvatarController:getInstance():findPermanentStatusId(self.m_avatar_statusId)
   self.tblViewCell1 = tblViewCell1
    self.m_libaoView = tn
    self.m_exchangeList = exchangeList

    local lf = utils.getExtendClass( 'todayCheckBox', true ):create( getLang('9461400'),"skinactauto",0xffffffff,true)
    lf:getSharedLabel():setColor(cc.c3b(248,223,94))
    lf:setPositionOnCenter(cc.p(360,22))
    lf:setCheckBoxBg("Activity_bg4.png",0.5)
    self.ui.m_bottom:addChild(lf)
    self.m_checkFlagComp = lf

    
    self:setSwitch("m_previewGroup",{getLang("52071404")},cc.p(0,GlobalDataCtr.isOpenCokPayment() and 50 or 0),function() end)
    self:setSwitch("m_touchGroup",{getLang("9461397"),getLang("9461398")}, self.m_switch_pos[1],handler(self,self.toggleIdx))

    self:getMgrIns():getInfoEvent():add(self.onInfoResp,self)
    -- registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():add(self.onPaymentBack,self)
    require("game.LiBao.ModifyLibaoMgrV1").getInstance():getReadyBuyEvent():add(self.readyToBuy,self)


    self:getShopMgrIns():getShopItemDataBackEvent():add(self.onGoodsBack,self)
    self:getShopMgrIns():getSellItem()
    -- getShopItemDataBackEvent
    self:getTouchPreviewEv():add(self.onpreviewIconTouch,self)
    ToolController:getUseItemEvent():add(self.refreshTool,self)
    -- registerScriptObserver(self, self.refreshTool, MSG_REFREASH_TOOL_DATA)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_bottomLine:setPositionY(self.ui.m_bottomLine:getPositionY() + Cocos_iPhoneXBottomSpace)
        self.m_checkFlagComp:setPositionY(Cocos_iPhoneXBottomSpace)
	end
   
    return true
end
function integrateSkinActNewView:doAction()
    self.ui.m_bottom:setScaleY(0)
    self.ui.m_bottom:stopAllActions()
    self.ui.m_bottom:runAction(cc.ScaleTo:create(0.2,1,1))
    self.tblViewCell1:runRewardAction()
end
function integrateSkinActNewView:onClickHall()
    local view = Drequire("game.WelfareIntegrate.integrateSkinAct.integrateSkinHall"):create(false,1)
    PopupViewController:addPopupView(view)
end

function integrateSkinActNewView:getTouchPreviewEv(  )
    local previewEv = self.m_previewEv
    if not previewEv then
        previewEv = utils.getEventClass(  ):create()
        self.m_previewEv = previewEv
    end
    return previewEv
end

function integrateSkinActNewView:getStatusInfoByItemId( itemId, key )
    return AvatarController:getInstance():getStatusInfoByItemId(itemId, key)
end

function integrateSkinActNewView:onGoodsBack( tbl )
    if not self.m_hadInitPreview then
        self.m_hadInitPreview = true
        local res = {}
        local reward_info = {}
        local status_id = self.m_avatar_statusId
        local face_name = self.m_avatar_face.facetbl[1]
        local itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "status", tostring( status_id), "itemId")
        table.insert(reward_info,{
            type = "7",
            value = {
                id = itemId,
                num = '0'
            },
            s_name = face_name,
            t_name = self.m_cell_uis[2]:getString()
        })

        for _,v in ipairs(tbl) do
            if v.m_info.isAvatar == "1" then
                local itemId = v:getBuyItemId()        
                local s_name,s_id = self:getStatusInfoByItemId(itemId, "effectart")
                if s_name == "" then
                    local tbl_frame = AvatarController:getInstance():findHeadFrameInfoByItemId(itemId)
                    local pic_name = nil
                    if tbl_frame then 
                        pic_name = tbl_frame.pic_name   --头像框没有effectart,有pic_name
                    end
                    s_name = pic_name

                    if not DynamicResourceController2:call("checkDynamicResource", s_name) then
                        s_name = nil
                    end
                end
                if not string.isNilOrEmpty(s_name) then
                    table.insert(reward_info,{
                        type = "7",
                        value = {
                            id = itemId,
                            num = '0'
                        },
                        s_name = s_name,
                        t_name = utils.getItemNameByItemId(itemId)
                    })
                end
            end
        end
        self.m_pre_reward_info = reward_info
        local ev = self:getTouchPreviewEv()
        local multi_node = utils.getMultiRewardNode(reward_info,{600,"icon_kuang.png",74,90,1,{cc.c3b(255, 255, 255),18},4 },ev)
        self.ui.m_switchRoot:addChild(multi_node)
        multi_node:setPosition(cc.p(-300,-120))
        multi_node:setVisible(self.m_curIdx == 1)
        self.m_preview_node = multi_node
    end
end

function integrateSkinActNewView:refreshTool( tbl )
    local data = dictToLuaTable(tbl)
    local reward = data.reward

    local lastItemUseView = PopupViewController:call("getCurrentPopupView")
    if lastItemUseView then
        lastItemUseView:setVisible(false)
    end

    repeat
        if not data then
            break
        end

        if not reward then
            break
        end

        local status_data = self.m_status_data
        if not status_data then
            status_data = CCCommonUtilsForLua:getGroupByKey("goods")
            self.m_status_data = status_data
        end

        local find_one = table.find(reward,function(cur)
            return cur.value and cur.value.itemId and self:getMgrIns():isPermanentSkin(cur.value.itemId,status_data)
        end)

        if not find_one then
            break
        end

        local itemId = tonumber(find_one.value.itemId)
       
        local ainfo = AvatarController:getInstance():call("getAvatarInfoByGoodsId", itemId)
        if nil == ainfo then
            break
        end
        
        local face_name = nil
        if AvatarType_Castle == ainfo:call("getAvatarType") then
            face_name = ainfo:call("getOutCastleConfigName")
        else
            face_name = ainfo:call("getName")
        end

        if string.isNilOrEmpty(face_name) then
            break
        end

        local view = Drequire("game.WelfareIntegrate.integrateSkinAct.integrateSkinShow"):create(face_name,find_one.value.
        rewardAdd,function (  )
            if lastItemUseView then
                lastItemUseView:setVisible(true)
            end
        end,itemId)
        PopupViewController:addPopupView(view)
        return
    until true

    if lastItemUseView then
        lastItemUseView:setVisible(true)
    end
end

function integrateSkinActNewView:readyToBuy( libao_id,libao_info )
    self.m_mysteryGift = nil
    if not self.m_checkFlagComp:getState() then
        return
    end

    local item = libao_info.item
    if string.isNilOrEmpty(item) then
        return
    end

    local item_arr = string.splitNSep(item,"|;")
    local find_one = table.find(item_arr,function(cur)
        return self:getMgrIns():isMysteryId(cur[1]) and tonumber(cur[2]) > 0
    end)

    if find_one then
        self.m_mysteryGift = find_one
    end
end

function integrateSkinActNewView:onPaymentBack( tbl )
    if not self.m_mysteryGift then
        return
    end

    local view = utils.getExtendClass("mysteryBoxOpen",true):create(function (  )
        local itemId = self.m_mysteryGift[1]
        -- local prev_count = PopupViewController:call("getInstance"):call("getCurrViewCount")
        ToolController:call("useTool", tonumber(self.m_mysteryGift[1]), tonumber(self.m_mysteryGift[2]), true, true)
    end)
    PopupViewController:addPopupView(view)
end

function integrateSkinActNewView:onInfoResp( tbl )
    if not tbl.taskArray then
        return
    end

    self.m_data = tbl
end

function integrateSkinActNewView:getConfitionFunc(  )
    local condFunc = self.m_condFunc
    if not condFunc then
        condFunc = utils.getExtendClass("conditionFunc",true):create({false})
        self:addChild(condFunc)
        self.m_condFunc = condFunc
    end
    return condFunc
end

function integrateSkinActNewView:onRateHelp( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end

    utils.showHelp( getLang('9461401'),getLang('9711730') )
end

-- setSwitch("m_touchGroup",{getLang("9461397"),getLang("9461398")},cc.p(ts.width/2,ts.height/2),handler(self,self.toggleIdx))
function integrateSkinActNewView:setSwitch( memName, names, pos, hd )
    local touchGroup = self[memName]
    if not touchGroup then
    	local switchR2 = self.ui.m_switchRoot
        -- local names = {getLang("9461397"),getLang("9461398")}
        local sw = self.ui.nodeccb:getContentSize().width
        local bw = sw / #names
        
        touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}},hd,true)
        switchR2:addChild(touchGroup)
        local ts = switchR2:getContentSize(  )
        touchGroup:setPosition( pos )
        self[memName] = touchGroup

        return #names
    end
end

function integrateSkinActNewView:toggleIdx( idx )
    self.m_curIdx = idx

    local is_tab1 = idx == 1
    self.ui.m_excahngeBg:setVisible(not is_tab1)
    self.ui.m_shopRoot:setVisible(not is_tab1)
   
    self.m_previewGroup:setVisible(is_tab1)
   
    if self.m_preview_node then
        self.m_preview_node:setVisible(is_tab1)
    end
    if self.m_touchGroup then
        self.m_touchGroup:setPosition(self.m_switch_pos[idx])
    end
    self.ui.m_topLine:setVisible(false)
    self.m_checkFlagComp:setVisible(is_tab1)
 

    if not is_tab1 then
        local shopNode = self.m_shopNode
        if not shopNode then
            shopNode = Drequire("game.WelfareIntegrate.integrateSkinAct.integrateSkinShop"):create(self.ui.m_shopList:getContentSize())
            self.m_shopNode = shopNode
            self.ui.m_shopList:addChild(shopNode)
            shopNode.m_numRoot:setPositionY(GlobalDataCtr.isOpenCokPayment() and -420 or -370)
        end

        shopNode:setVisible(not is_tab1)
    end

end

function integrateSkinActNewView:getRewardRequester(  )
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

function integrateSkinActNewView:onGetRewardDetailBack( data,fromType )
    local info_data = self.m_data
end

return integrateSkinActNewView