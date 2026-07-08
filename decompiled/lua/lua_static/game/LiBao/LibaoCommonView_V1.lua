local AdCellSize = cc.size(640, 570)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local superClass,itemCell = Drequire("game.LiBao.LibaoCommonView")
local itemCell = superClass.itemCellClass
local LibaoCommonView_V1 = class("LibaoCommonView_V1", superClass, utils.getExtendClass("adaptXSBottomClass"))

local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local LibaoGroupShowView = require("game.LiBao.LibaoGroupShowView")


-- showType 0:不显示下方逻辑，1:显示下方相信信息， 2:瀑布流方式礼包显示
-- libaoList 用来查看礼包组
function LibaoCommonView_V1:pre_create(param,uiIns,libaoList)
    self.m_param = param
    self.m_uiIns = uiIns
    self.m_libaoList = libaoList
    self.m_ccbType = atoi(param and param.ccbType)
    if param and param.itemData then
        self.libaoId = param.itemData.id
        LibaoLocalizationController:parseBgSetting(param.itemData.id, param.itemData.para8)
    end

    -- assert(not string.isNilOrEmpty( param.itemData.priceGroup))
    self.m_tabTag_ = 1012
    CCLoadSprite:call("loadDynamicResourceByName", "libao_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LibaoGaiBanV1_face")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    if self.m_ccbType == 1 then
        ccbiURL = "ccbi/Lua_GoldAdCommonCellUp2.ccbi"
    else
        ccbiURL = "ccbi/Lua_GoldAdCommonCellUpV1.ccbi"
    end
    ccbiURL = param.ccbi or  ccbiURL
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("LibaoCommonView_V1 loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self.viewSize = param.viewSize or AdCellSize
    self.showType = param.showType or 0
    if param.m_canBuy ~= nil then
        self.m_canBuy = param.m_canBuy
    end
    if param.m_buyCheck ~= nil then
        self.m_buyCheck = param.m_buyCheck
    end

    local offset = 0
    self:setContentSize(self.viewSize)
    if self.showType == 1 and CCCommonUtilsForLua:call("checkBeIphoneX") then
        offset = Cocos_iPhoneXBottomSpace
        self.viewSize = cc.size(self.viewSize.width, self.viewSize.height - offset)
    end
    self.offsetForPhoneX = offset

    self:addChild(nodeccb)
    nodeccb:setPosition(cc.p(self.viewSize.width*0.5, self.viewSize.height + self.offsetForPhoneX))
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"

    if CCCommonUtilsForLua:isFunOpenByKey("pack_percentage") then
        self.m_percentNode:setVisible(true)
        if self.showType ~= 0 then
            -- self.m_percentNode:setPositionY(self.m_percentNode:getPositionY() + 27)
        end
    else
        self.m_percentNode:setVisible(false)
    end

    self.loadingAnim = Drequire("game.common.LoadingIconNode").create()
    self.m_nodeLoading:addChild(self.loadingAnim)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanup()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    if self.showType ~= 0 then
        self.m_downBaseNode:setVisible(true)
        self.m_upBuyNode:setVisible(false)
        self:initDownNodeInfo()
    else
        self.m_downBaseNode:setVisible(false)
        self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.m_newPriceLabel ,hideNodeName = "m_newPriceLabel",parent = self})
    end
   
   
    
    self:refresh(param)
    
    if self.m_hourglass then 
        self.m_hourglass:setPositionY(self.m_hourglass:getPositionY() + 5)
    end 
    
    if self.m_timeLabel then 
        self.m_timeLabel:setPositionY(self.m_timeLabel:getPositionY() + 2)
    end 
   
    -- self.m_multipleAnim = Drequire("game.activity.LibaoMultiple.LibaoMultipleNode").create()
    -- self.m_nodeMultiple:addChild(self.m_multipleAnim)
    -- self:updateMultipleNode()
    --初始化界面
 
    
    return self
end

function LibaoCommonView_V1:create( param,uiIns,libaoList )
    return self:pre_create(param,uiIns,libaoList)
end

function LibaoCommonView_V1:isEnableGroupTabBtn(  )
    return not table.isNilOrEmpty(self.m_sameGroupData)
end

function LibaoCommonView_V1:refreshGroupTab(  )

    local param = self.m_param
    local curIdx = param.index + 1
    local childTag = self.m_tabTag_
    local tab_comp = self:getChildByTag(childTag)

    -- 为什么要这样存? 因为每次 tab_comp 都是删除后创建的
    if tab_comp then
        self:removeChildByTag(childTag)
        tab_comp = nil
    end

    if not self:isEnableGroupTabBtn() then
        return
    end

    local _,ori_showIndex = table.find(self.m_sameGroupData,function ( cur )
        return cur.id == param.itemData.id
    end)
    
    if not tab_comp then

        local offsetX = 580 
        if self.m_nodeItemCount and  self.m_nodeItemCount:isVisible() then 
            offsetX = 610
        end 
        tab_comp = Drequire("game.LiBao.LibaoGroupBtn").create(
            self:initExchangeInfo(),handler(self,self.handleBtnClick),nil,ori_showIndex)
        tab_comp:setCompPosition(self.m_uiIns and self.m_uiIns.m_tagBtnOriPos or cc.p(offsetX,75))
        tab_comp:setTag(childTag)
        self:addChild(tab_comp)

        tab_comp:setCurShow(ori_showIndex)
        if self.m_uiIns and self.m_uiIns.m_needAdaptForItemGet then
            self:adaptForItemGetMethodView()
        end

        self:adaptForXS({{node=tab_comp,offy=Cocos_iPhoneXBottomSpace}})
    end
end

function LibaoCommonView_V1:setCurShow( showIndex )
    local childTag = self.m_tabTag_
    local tab_comp = self:getChildByTag(childTag)
    if tab_comp and showIndex then
        tab_comp:setCurShow(showIndex)
    end
end

function LibaoCommonView_V1:handleBtnClick( tab_idx )
    local libaoData = self.m_sameGroupData[tab_idx]
    local _ = self.m_uiIns and self.m_uiIns:refreshLibao(libaoData,self.m_param.index + 1)
end

function LibaoCommonView_V1:refresh(param)
    param = param or self.m_param
    if table.isNilOrEmpty(param) then
        return
    end
    self.m_param = param
    self.m_sameGroupData = ModifyLibaoMgrInst:getSameGroupData(param.itemData,self.m_libaoList)
    

     if self.m_param and self.m_param.itemData then
     
       
        if  self.payButton then 
              self.payButton:setNotChange(LiBaoController.getInstance():IsLibaoByIpCountry(self.m_param.itemData.para4))
        end 
       
     end 
    -- 同步下载礼包资源
    if isFunOpenByKey("gift_sync_res") then
        local isDownloading = false
        if string.isNilOrEmpty(param.itemData.popup_image) == false and string.isNilOrEmpty(param.itemData.md5) == false then
            if LiBaoController:getInstance():call("checkGiftFilesOk", param.itemData.popup_image, param.itemData.md5, param.itemData.type) == false then
                isDownloading = true
                LuaController:call("luaUpdateNewResource", param.itemData.popup_image, param.itemData.md5, 3)
            end
        end
        if isDownloading then
            self.loadingAnim:showAnim()
        else
            self.loadingAnim:hideAnim()
        end
    end

    self.m_buyTargetItemId = nil
    if param then
        self.itemData = param.itemData
        if param.m_canBuy ~= nil then
            self.m_canBuy = param.m_canBuy
        end
        self.m_buyTargetItemId = param.buyTargetItemId
    end
    if param and param.itemData then
        self.libaoId = param.itemData.id
        LibaoLocalizationController:parseBgSetting(param.itemData.id, param.itemData.para8)
    end
    
    local itemData = self.itemData

    self.m_costBtn:setVisible(true)
    self.m_percentNode:setVisible(true)
    self.m_titleSpr:removeAllChildren()
    self.m_pHeroNode:setVisible(false)
    if self.m_nodeItems then
        self.m_nodeItems:removeAllChildren()
    end
    if itemData.id == - 1 then
        -- 走默认界面
        self.m_baseInfoNode:setVisible(false)
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        self.m_titleSpr:setSpriteFrame(frame)
        self.m_costBtn:setVisible(false)
        self.m_titleLabel:setString(getLang(itemData.name))
        self.m_percentNode:setVisible(false)
    else
        -- 名称
        self.m_titleLabel:setString(getLang(itemData.name) .. (itemData._testFlag and itemData._testFlag or ""))
        
        self.m_baseInfoNode:setVisible(true)
        -- 获得金币
        self.m_getGoldNumText:setString(itemData.gold_doller)

        -- 限购一次
        if itemData.popup_image ~= "envelope_gift" then
            self.m_desLabel:setVisible(true)
            self.m_desLabel:setString(getLang("101237"))    --101237=限购一次
        else
            self.m_desLabel:setVisible(false)
        end

        self:updateLibaoTime()

        -- 支付价格
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.m_newPriceLabel:setString(newPrice)
        
        if self.payButton then 
            local  bullionPrice = math.ceil(tonumber(itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 
        local popImg = itemData.popup_image
        -- 背景图
        local curLanguage = LocalController:call("getLanguageFileName")
        if curLanguage == "zh_CN" then
            curLanguage = "CN"
        elseif curLanguage == "zh_TW" then
            curLanguage = "TW"
        else
            curLanguage = string.upper(curLanguage)
        end

        local frame
        local rootPath = string.join("", self.rootPath, "/resources/", popImg)
        if curLanguage then
            local cfg_file = string.join("", self.rootPath, "/resources/", popImg, "_localize.lua")

            local localizeList = nil
            if cc.FileUtils:getInstance():isFileExist(cfg_file) then
                localizeList = require(string.join("", "resources/", popImg, "_localize.lua"))
            end
            if localizeList then
                if localizeList[curLanguage] then
                    local resFile = string.join("", rootPath, "_localize", localizeList[curLanguage], ".plist")
                    if cc.FileUtils:getInstance():isFileExist(resFile) then
                        loadLuaResource(resFile)
                        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(string.join("", popImg, "_localize", localizeList[curLanguage], ".png"))
                    end
                end
            else
                local resFile = rootPath.."_localize.plist"
                if cc.FileUtils:getInstance():isFileExist(resFile) then
                    loadLuaResource(resFile)
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(string.join("", popImg, "_", curLanguage, "_view_v4.jpg"))
                    if frame == nil then
                        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(string.join("", popImg, "_", curLanguage, "_view_v4.png"))
                    end
                end
            end
        end

        if not frame then
            local resFile = rootPath..".plist"
            if cc.FileUtils:getInstance():isFileExist(resFile) then
                loadLuaResource(resFile)
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
                if nil == frame then
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
                end
            end
        end

        if not frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
        end

        if not frame then
            -- 再为空取默认图片
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        end

        self.m_titleSpr:setSpriteFrame(frame)

        self:setAvatar(itemData)

        -- 显示折扣比率
        self.m_percentLabel:setString(itemData.percent.."%")

        if itemData.item then
            local itemList = string.split(tostring(itemData.item), "|")
            if self.m_ccbType == 1 then
                local itemSize = #itemList
                local offset = 80
                local posX = 0
                if itemSize > 1 then
                    posX = (itemSize / 2) * -1 * offset + 40
                end
                for i,v in ipairs(itemList or {}) do
                    local itemInfo = string.split(v, ";")
                    if i == 1 then
                        self.m_heroId = HeroManager:getHeroIdByPieceId(itemInfo[1])
                    end
                    if self.m_nodeItems then
                        if #itemInfo >= 2 then
                            local goods_icon = utils.makeGoodsIcon(itemInfo[1], itemInfo[2], nil,{"blankFrame.png", 70,1,{cc.c3b(255, 248, 61),20} })
                            self.m_nodeItems:addChild(goods_icon)
                            goods_icon:setPosition(cc.p(posX + offset*(i-1), -50))
                            goods_icon.m_nameTxt:setPositionY(goods_icon.m_nameTxt:getPositionY() - 10)
                            local icon_bg = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
                            icon_bg:setSpriteFrame(CCLoadSprite:call("getSF", "blankFrame.png"))
                        end
                    else
                        break
                    end
                end
            else
                for i,v in ipairs(itemList or {}) do
                    local itemInfo = string.split(v, ";")
                    self.m_heroId = HeroManager:getHeroIdByPieceId(itemInfo[1])
                    break
                end
            end
        end

        --英雄跳转
        if CCCommonUtilsForLua:isFunOpenByKey("general_office_optimize") then
            if self.m_heroId then
                self.m_pHeroNode:setVisible(true)
                local bgPic = CCCommonUtilsForLua:getPropById(tostring(self.m_heroId), "pic") .. ".png"
                local cf = CCLoadSprite:call("getSF",bgPic)
                if cf ~= nil then
                    self.m_pHeroIcon:setSpriteFrame(cf)
                    CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_pHeroIcon, 60, true)
                end

                self.m_pPreViewLbl:setString(getLang("132146")) --132146=预览
            end
        end
    end

    if itemData.options and self.m_buyTargetItemId and itemData.hasChangeGroup ~= true then
        local index = nil
        for i, v in pairs(itemData.options) do
            local pos = string.find(v, self.m_buyTargetItemId..";")
            if pos ~= nil then
                index = i
                break
            end
        end
        if index then
            self.m_buyTargetItemId = nil
            LibaoCommonFunc.setGroupIndexById(itemData.id, index)
        end
    end

    local limitBuyVisible = true
    if self.showType ~= 0 then
        self:setTableView()
        -- 支付价格
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.m_newDownPriceLabel:setString(newPrice)
        self.m_newDownPriceLabel:setVisible( true )

        local oldPrice = LuaController:call("getDollarString", itemData.oldprice, "")
        self.m_oldDownPriceLabel:setString(oldPrice)
        self.m_oldDownPriceLabel:setVisible( true )
         
        if self.payButton then 
            local  bullionPrice = math.ceil(tonumber(itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 
       

        self.m_soleOutSpr:setVisible(itemData.bought)

        local size = self.m_oldPriceSign:getContentSize()
        local lblSize = self.m_oldDownPriceLabel:getContentSize()
        -- self.m_oldPriceSign:setScaleX(lblSize.width/size.width)
        self.m_oldPriceSign:setVisible( true )
        self.m_arrowPic:setVisible( true )

        local width_1 = self.m_newDownPriceLabel:getContentSize().width
        local width_2 = self.m_oldDownPriceLabel:getContentSize().width
        local width_max = 155
        local width_max_2 = 160
        if width_1 > width_max or width_2 > width_max then
            -- local scale = math.min(width_max/width_1, width_max/width_2)
            self.m_oldDownPriceLabel:setScale(width_max_2/width_2)
            self.m_newDownPriceLabel:setScale(width_max/width_1)
        end

        -- 中间的描述信息
        self.m_upDesLabel:setString(LibaoCommonFunc.getItemLangDes(itemData))

        if itemData.m_stamp == "" then
            self.m_stampNode:setVisible(false)
        else
            self.m_stampNode:setVisible(true)
            self.m_stampNode:removeAllChildren()
            local tbl = string.split(itemData.m_stamp, "|")
            
            for key, stampPath in pairs(tbl) do
                if stampPath ~= "" then
                    local img = CCLoadSprite:call("createSprite", stampPath..".png")
                    self.m_stampNode:addChild(img)
                    img:setPositionY(img:getContentSize().height*0.5)
                end
            end
        end
        self:addTableViewBg()
        self:applyMidLocalization()
    else
        -- 礼包商店暂无展示组合礼包的地就只能再名字上想辙
        if itemData.options then
            local key = LibaoCommonFunc.getGroupIndexById(itemData.id)
            self.m_titleLabel:setString(string.join("", getLang(itemData.name), "(", getLang("9450000", "#"..key), ")"))
        end

        local valid_libao = self.itemData.id ~= -1
        if valid_libao then
            local _,exItems = LibaoCommonFunc.getGoldItemList_modifyLibaoV1(self.itemData, true)
            self:setExItems(exItems)
        else
            limitBuyVisible = false
        end
    end
    self.m_limitBuyNode:setVisible(limitBuyVisible)
    -- self.m_canBuy = self:checkVipStatus(itemData)

    if self.m_canBuy == false then 
        CCCommonUtilsForLua:call("setSpriteGray", self.m_btnSprite, true)
        self.m_costBtn:setEnabled(false)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.m_btnSprite, false)
        self.m_costBtn:setEnabled(true)
    end
    self:applyLiBaoBgBtnLocalization()
    self:updateLibaoCountInfo()
    self:refreshLimitBuy()
    self:refreshGroupTab()
    self:handleDiamondBuyButton()
    self:hanldeGuidHnad()
    self:updateMultipleNode()
end

function LibaoCommonView_V1:hanldeGuidHnad(  )
    local in_guide_state = self:getMgrIns():accessGuideOpenPriceGroup()
    local guid_hand = self.m_guid_hand

    if in_guide_state and self:isEnableGroupTabBtn() then
        local childTag = self.m_tabTag_
        local tab_comp = self:getChildByTag(childTag)

        if tab_comp then
            if not guid_hand then
                guid_hand = utils.getExtendClass( 'guideHand' ).create(0xfffffff)
                self.m_guid_hand = guid_hand
                local pa = tab_comp:getParent(  )
                local px,py = tab_comp:getPosition(  )
                guid_hand:setPosition( cc.p(px - 30,py + 50) )
                pa:addChild(guid_hand,tab_comp:getLocalZOrder(  ) + 1)
                guid_hand:setShow(true)
                guid_hand:setScaleY( -1 )
            end
            guid_hand:setShow(true)
            self:getMgrIns():getEmitPriceGrouEvent():add(self.hideGuideHand,self)

            if not self:getMgrIns():accessGuideCharacterFlag() then
                self:runAction(utils.getDelayAction( 0.01, function (  )
                    local pa = self:getParent(  )
                    pa = pa and pa:getParent(  )
                    pa = pa and pa:getParent(  )
                    if pa and pa.curShowCellIndex == self.m_param.index + 1 then
                        self:getMgrIns():accessGuideCharacterFlag(true)
                        local guider = utils.getExtendClass( 'guideCharacter', true ):create(nil,{getLang( '350632' ),getLang( '350633' )})
                        guider:setShow(true,10)
                    end
                end ))
            end
        end
    else
        if guid_hand then
            guid_hand:setShow(false)
        end
    end
end

function LibaoCommonView_V1:hideGuideHand(  )
    local guid_hand = self.m_guid_hand
    if guid_hand then
        guid_hand:setShow(false)
    end
end

function LibaoCommonView_V1:initExchangeInfo()
    local res = {}
    for k,v in ipairs(self.m_sameGroupData) do
        table.insert(res,LuaController:call("getDollarString", v.dollar, v.product_id))
    end
    return res
end

function LibaoCommonView_V1:setTableView()
    local exItems = nil
    self.m_itemListTbl,exItems = LibaoCommonFunc.getGoldItemList_modifyLibaoV1(self.itemData, true)
    -- self.m_itemListTbl,exItems = LibaoCommonFunc.getGoldItemList(self.itemData, true)
    for k,v in pairs(self.m_itemListTbl) do 
        v.libaoId = self.libaoId
    end
    -- dump(self.m_itemListTbl, "self.m_itemListTbl is: "..self.libaoId)
    -- local groupHeight = 0
    local listViewSize = self.m_infolistNode:getContentSize()
    listViewSize = cc.size(listViewSize.width, listViewSize.height - 20)
    
    if self.itemData.options then
        -- 存在组合礼包
        local tmpItemData =  self.itemData
        tmpItemData.libaoId = self.libaoId
        table.insert(self.m_itemListTbl, 1, {type = 100, itemData = tmpItemData})
    end

    if self.m_itemListView then
        self.m_itemListView:setViewSize(listViewSize)
        self.m_itemListView:reloadData()
    else
        local function createFunc(index)
            local item = itemCell.new()
            return item:create({
                itemData = self.m_itemListTbl[index + 1],
                parentNode = self.m_infolistNode,
            },self.libaoId)
        end

        local function refreshFunc(cell, index)
            self.m_itemListTbl[index + 1].libaoId = self.libaoId
            cell:refresh({
                itemData = self.m_itemListTbl[index + 1],
                parentNode = self.m_infolistNode,
                })
        end

        local function cellSizeFunc(view, index)
            return itemCell.getCellSize(self.m_itemListTbl[index+1])
        end

        local function _numFunc()
            return #self.m_itemListTbl
        end
        self.m_itemListView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSize    = itemCellSize,
            cellSizeFunc = cellSizeFunc,
        })

        self.m_infolistNode:addChild(self.m_itemListView)
    end

    if self.showType == 2 then
        self.m_itemListView:setTouchEnabled(false)
    end

    self:setExItems(exItems)
end

function LibaoCommonView_V1:setExItems( exItems )
    if not table.isNilOrEmpty(exItems) then
        local posX = -128
        if self.m_ccbType == 1 then
            posX = -170
        end
        for i,v in ipairs(exItems) do
            local node_tag = 1010 + i
            local beforeNode = self.m_baseInfoNode:getChildByTag(node_tag)
            if beforeNode then
                self.m_baseInfoNode:removeChildByTag(node_tag)
            end
            local goods_icon = utils.makeGoodsIcon(v.itemId,v.num,nil,{"blankFrame.png",
            70,1,{cc.c3b(255, 230, 159),26} })
            self.m_baseInfoNode:addChild(goods_icon)
            goods_icon:setTag(node_tag)
            goods_icon:setPosition(cc.p(posX + 80*(i-1), -50))
            goods_icon:setScale(0.8)
            goods_icon.m_nameTxt:setPositionY(goods_icon.m_nameTxt:getPositionY() - 15)
            local icon_bg = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
            icon_bg:setSpriteFrame(CCLoadSprite:call("getSF", "blankFrame.png"))
        end

        local sc = #exItems == 1 and cc.size(200,80) or cc.size(340,80)
        self.m_exItemBg:setPreferredSize(sc)
    end

    self:handleActRewards(exItems)
    local is_diamon_libao = self:isDiamondLibao()
    self.m_baseInfoNode:setVisible( not is_diamon_libao )
    self.m_desLabel:setVisible( false )

    local ori_p = self.m_ori_p
    if not ori_p then
        ori_p = cc.p(self.m_percentNode:getPosition(  ))
        self.m_ori_p = ori_p
    end

    self.m_percentNode:setPosition( ori_p )
    

    if is_diamon_libao then
        self.m_percentNode:setPosition( cc.pAdd( ori_p,cc.p(-100,-48) ))
    end
end

function LibaoCommonView_V1:onClickBtn(tType,tKey)
end

function LibaoCommonView_V1:refreshLimitBuy(  )
    local itemData = self.m_param.itemData
    local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(itemData),
                    LiBaoController.getInstance():getLiBaoMaxCount(itemData)

    local noLimit = max == -1
    local strTxt = noLimit and getLang("350318") or string.format("%s %s/%s",getLang("350317"),cur,max)
    self.m_xiangou1:setString(strTxt)

end

function LibaoCommonView_V1:getMgrIns(  )
    return ModifyLibaoMgrInst
end

function LibaoCommonView_V1:hasExItems(  )
    local _,exItems = LibaoCommonFunc.getGoldItemList_modifyLibaoV1(self.itemData, true)
    return not table.isNilOrEmpty(exItems)
end

function LibaoCommonView_V1:adaptForItemGetMethodView(  )
    if self:isEnableGroupTabBtn() then
        local need_left_arr = self.m_need_left_arr
        if not need_left_arr then
            need_left_arr = {
                {self.m_percentNode,-10},
                {self.m_baseInfoNode,-10},
                {self.m_upBuyNode,-80},
            }
            self.m_need_left_arr = need_left_arr
        end

        local hasExItems = self:hasExItems()
        for i,v in ipairs(need_left_arr) do
            if i == 3 or hasExItems then
                local ori_x = v[1].m_oriX
                if not ori_x then
                    ori_x = v[1]:getPositionX()
                    v[1].m_oriX = ori_x
                end
                v[1]:setPositionX(ori_x + v[2])
            end
        end

        local ori_position = cc.p(580,120)
        local tab_comp = self:getChildByTag(self.m_tabTag_)
        if tab_comp then
            tab_comp:setPosition(ori_position)
            tab_comp:accessOriPos(ori_position)
        end
    end
end

function LibaoCommonView_V1:onClickPreview()
    local lua_path = "game.hero.NewUI_v2.HeroMainView"
    local datalist =
    {
        [1] = self.m_heroId
    }
    local view = Drequire(lua_path):create(self.m_heroId, datalist, true, true)
    PopupViewController:call("removeLevel4PopupView")
    PopupViewController:addPopupInView(view)
end

--处理没有活动奖励
function LibaoCommonView_V1:handleActRewards( exItems )
    local hasExItems = not table.isNilOrEmpty(exItems)

    self.m_exItemBg:setVisible(hasExItems)
    local exPos = self.m_exItemPos
    if not exPos then
        exPos = {cc.p(0,0),cc.p(5,-40)}
        self.m_exItemPos = exPos
    end

    local posIdx = hasExItems and 1 or 2
    self.m_disCountNode:setPosition(exPos[posIdx])
end

function LibaoCommonView_V1:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    registerScriptObserver(self, self.getLuaPackDown, msg_lua_pack_down)

    registerScriptObserver(self, self.refresh, GOLDEXCHANGE_SHOW_REFRESH)
    self:updateLibaoCountInfo()
    registerScriptObserver(self, self.updateMultipleNode, 'Libao_Multiple_Status_Change_End')
end

function LibaoCommonView_V1:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, msg_lua_pack_down)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_REFRESH)
    unregisterScriptObserver(self, 'Libao_Multiple_Status_Change_End')
end

function LibaoCommonView_V1:onCleanup(  )
    self:getMgrIns():getEmitPriceGrouEvent():remove(self.hideGuideHand,self)
end

function LibaoCommonView_V1:updateMultipleNode()
    -- if self.m_multipleAnim == nil then 
    --     return 
    -- end
    -- dump("刷新双倍")
    -- self.m_multipleAnim:hideAnim()
    -- local liaboMulIns = require('game.activity.LibaoMultiple.LibaoMultipleMgr').getInstance()
    -- if liaboMulIns:isStatusActive() then
    --     if liaboMulIns:getActId() == "57615" then 
    --         for _, v in pairs(liaboMulIns.m_curData.productArr) do
    --             if self.m_param.itemData.product_id == v.product_id and v.state ~= "1" then 
    --                 self.m_multipleAnim:showAnim()
    --             end
    --         end
    --     end
    -- end
end

function LibaoCommonView_V1:setAvatar(itemData)
    self.m_avatar_tbls = {}
    if itemData.para6 and itemData.para6 ~= "" then
        -- itemData.para6 = "face_sd_out,320,130,0.85|Wings_sd_face,320,130,0.85|Nameplate_10_face,420,230,0.5|march_santaclaus_face,0,0,0.5,520,330,13"
        local avatarTbl = string.split(itemData.para6, "|")
        -- dump(itemData.para6,"itemData.para6")
        for i, avatarInfo in pairs(avatarTbl) do
            if avatarInfo ~= "" then
                local tbl = string.split(avatarInfo, ",")
                if tbl[1] ~= "" then
                    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1],tbl)
                    self.m_titleSpr:addChild(avatarShow)
                    table.insert(self.m_avatar_tbls,{facenode=avatarShow,facetbl=tbl})
                    if tbl[2] then
                        avatarShow:setPositionX(tonumber(tbl[2]))
                    end
                    if tbl[3] then
                        avatarShow:setPositionY(tonumber(tbl[3]))
                    end
                    if tbl[4] then
                        avatarShow:setScale(tonumber(tbl[4]))
                    end
                end
            end
        end
    end
end

return LibaoCommonView_V1

