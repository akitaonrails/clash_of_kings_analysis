-- @Author:fenghaibin 
-- @Date: 2020-06-30
-- @Description: 新召回礼包主页面CELL
local InviteLibaoCell = class("InviteLibaoCell", cc.TableViewCell)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
function InviteLibaoCell:ctor()
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function InviteLibaoCell:create(selectEvent)
    local cell = InviteLibaoCell.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(cell,"InviteLibaoCell.ccbi",0,viewSize,true,{"onClickCostBtn"})
    cell.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    cell.ctl = require("game.callFriends_v2.inviteLibao.InviteLibaoController"):getInstance()
    if cell:initView() then
    	return cell
    end
end

function InviteLibaoCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
end

function InviteLibaoCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function InviteLibaoCell:initView()
    self.m_tabTag_ = 1012
    return true
end

function InviteLibaoCell:refreshCell( itemData, idx )
    self:resetData(itemData)
    -- 选择tab
    self:refreshGroupTab()
end

function InviteLibaoCell:clearLibaoView()
    self.ui.m_upBuyNode:setVisible(false)
    self.ui.m_limitNode:setVisible(false)
    self.ui.m_baseInfoNode:setVisible(false)
    self.ui.m_percentNode:setVisible(false)
    self.ui.m_alreadyBuy:setString(getLang("169108"))
    self.ui.m_alreadyBuy:setVisible(true)
end

function InviteLibaoCell:resetData(itemData)
    self.ui.m_costBtn:setEnabled(true)
    self.ui.m_inReqPayMent = false
    if table.isNilOrEmpty(itemData) or itemData.m_limitBuy then
    -- if 1 then
        self:clearLibaoView()
        return
    end
    LibaoLocalizationController:parseBgSetting(itemData.id, itemData.para8)
	local libaoList = self.ctl:getAllInviteLibaoList()
    self.m_sameGroupData = ModifyLibaoMgrInst:getSameGroupData(itemData, libaoList)

    self.exchangeData = itemData
    self.libaoId = itemData.id
    self.ui.m_titleLabel:setString(getLang(itemData.name))
    self.ui.m_titleSpr:removeAllChildren()
    -- 获得金币
    self.ui.m_getGoldNumText:setString(itemData.gold_doller)
    -- 显示折扣比率
    self.ui.m_percentLabel:setString(itemData.percent.."%")
    -- 支付价格
    local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    self.ui.m_newPriceLabel:setString(newPrice)
    -- 背景图
    local popImg = itemData.popup_image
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
    self.ui.m_titleSpr:setSpriteFrame(frame)

    -- 购买按钮bg
    self:applyLiBaoBgBtnLocalization()
    -- 剩余时间
    self:refreshLimitBuy()
    -- 礼包赠送额外物品
    local exItems = nil
    self.m_itemListTbl,exItems = LibaoCommonFunc.getGoldItemList_modifyLibaoV1(itemData, true)
    -- exItems = {{["itemId"]="36004193",["num"]="60000"},
    --             -- {["itemId"]="36004193",["num"]="60000"},
    --             {["itemId"]="36004193",["num"]="60000"}}
    self:setExItems(exItems)
end

--对礼包底部”购买“按钮本地化
function InviteLibaoCell:applyLiBaoBgBtnLocalization( )
    if not LibaoLocalizationController:isFuntionOpen() then
        return
    end
    local btnPic = LibaoLocalizationController:getBtnBg(self.libaoId)
    if self.ui.m_btnSprite and (btnPic ~= nil) and (btnPic ~= "") then
        self.ui.m_btnSprite:setSpriteFrame(CCLoadSprite:call("loadResource", btnPic))
    elseif self.ui.m_btnSprite then
        self.ui.m_btnSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "Btn_Buy_gold_new.png"))
    end
end

function InviteLibaoCell:refreshLimitBuy(  )
    local itemData = self.exchangeData
    local cur,max = ModifyLibaoMgrInst:getLiBaoBuyTimes(itemData),
                    LiBaoController.getInstance():getLiBaoMaxCount(itemData)

    local noLimit = max == -1
    local strTxt = noLimit and getLang("350318") or string.format("%s %s/%s",getLang("350317"),cur,max)
    self.ui.m_xiangou1:setString(strTxt)
end

-- 更新礼包显示时间
function InviteLibaoCell:updateLibaoTime()
    local lastTime = self:getLibaoLeftTime()
    self.ui.m_timeLabel:setString(format_time(lastTime))
end

function InviteLibaoCell:update()
    if self.exchangeData and self.exchangeData.id ~= - 1 then
        self:updateLibaoTime()
    end
end

function InviteLibaoCell:getLibaoEndTimeStamp(  )
    local et = ActivityController.getInstance():getActRangeTime("57540")
    return self.exchangeData["end"] < et and self.exchangeData["end"] or et
end

function InviteLibaoCell:getLibaoLeftTime(  )
    local curTime = self.exchangeData.serverTimeFlag and utils.timeNow(  ) or getWorldTime()
    local lastTime = 0
    local te = self:getLibaoEndTimeStamp()
    if self.exchangeData.time > 0 and not self.m_redirectGetEndTimeFlag then
        local gapTime = te - curTime
        local count = math.floor(gapTime/(self.exchangeData.time*3600))
        lastTime = te - self.exchangeData.time*3600*count - curTime
    else
        lastTime = te - curTime
    end
    if lastTime < 0 then
        lastTime = 0
    end
    return lastTime
end

function InviteLibaoCell:setExItems( exItems )
    if not table.isNilOrEmpty(exItems) then
        for i,v in ipairs(exItems) do
            local node_tag = 1010 + i
            local beforeNode = self.ui.m_baseInfoNode:getChildByTag(node_tag)
            if beforeNode then
                self.ui.m_baseInfoNode:removeChildByTag(node_tag)
            end
            local goods_icon = utils.makeGoodsIcon(v.itemId,v.num,nil,{"blankFrame.png",
            70,1,{cc.c3b(255, 248, 61),20} })
            self.ui.m_baseInfoNode:addChild(goods_icon)
            goods_icon:setTag(node_tag)
            goods_icon:setPosition(cc.p(-128 + 80*(i-1),-50))
            goods_icon:setScale(0.8)
            goods_icon.m_nameTxt:setPositionY(goods_icon.m_nameTxt:getPositionY() - 10)
            local icon_bg = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
            icon_bg:setSpriteFrame(CCLoadSprite:call("getSF", "blankFrame.png"))
        end
        local sc = #exItems == 1 and cc.size(200,80) or cc.size(340,80)
        self.ui.m_exItemBg:setPreferredSize(sc)
    end
    self:handleActRewards(exItems)
    self.ui.m_desLabel:setVisible( false )
end

--处理没有活动奖励
function InviteLibaoCell:handleActRewards( exItems )
    local hasExItems = not table.isNilOrEmpty(exItems)

    self.ui.m_exItemBg:setVisible(hasExItems)
    local exPos = self.m_exItemPos
    if not exPos then
        exPos = {cc.p(0,0),cc.p(5,-40)}
        self.m_exItemPos = exPos
    end

    local posIdx = hasExItems and 1 or 2
    self.ui.m_disCountNode:setPosition(exPos[posIdx])
end

function InviteLibaoCell:refreshGroupTab(  )
    local childTag = self.m_tabTag_
    local tab_comp = self.ui.m_tabNode:getChildByTag(childTag)
    -- 为什么要这样存? 因为每次 tab_comp 都是删除后创建的
    if tab_comp then
        self.ui.m_tabNode:removeChildByTag(childTag)
        tab_comp = nil
    end
    if not self:isEnableGroupTabBtn() then
        return
    end
    local _,ori_showIndex = table.find(self.m_sameGroupData,function ( cur )
        return cur.id == self.exchangeData.id
    end)
    if not tab_comp then
        tab_comp = Drequire("game.LiBao.LibaoGroupBtn").create(
            self:initExchangeInfo(),handler(self,self.handleBtnClick),nil,ori_showIndex)
        -- tab_comp:setCompPosition(cc.p(0,0))
        tab_comp:setTag(childTag)
        tab_comp:setScale(0.75)
        self.ui.m_tabNode:addChild(tab_comp)
        tab_comp:setCurShow(ori_showIndex)
    end
end

function InviteLibaoCell:setCurShow( showIndex )
    local childTag = self.m_tabTag_
    local tab_comp = self:getChildByTag(childTag)
    if tab_comp and showIndex then
        tab_comp:setCurShow(showIndex)
    end
end

function InviteLibaoCell:isEnableGroupTabBtn(  )
    return not table.isNilOrEmpty(self.m_sameGroupData)
end

function InviteLibaoCell:handleBtnClick( tab_idx )
    local libaoData = self.m_sameGroupData[tab_idx]
    self:resetData(libaoData)
end

function InviteLibaoCell:initExchangeInfo()
    local res = {}
    for k,v in ipairs(self.m_sameGroupData) do
        table.insert(res,LuaController:call("getDollarString", v.dollar, v.product_id))
    end
    return res
end

function InviteLibaoCell:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchMoreNode1, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function InviteLibaoCell:onTouchMoved(x, y)
end

function InviteLibaoCell:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 
        or table.isNilOrEmpty(self.exchangeData) 
        or self.ui.m_inReqPayMent then 
    	return 
    end
    local viewClass = Drequire("game.callFriends_v2.inviteLibao.InviteLibaoShowItemView")
    local view = viewClass:create(self.exchangeData)
    PopupViewController:addPopupView(view)
end

function InviteLibaoCell:onClickCostBtn( )
	if self.exchangeData then
        self.ui.m_costBtn:setEnabled(false)
        self.ui.m_inReqPayMent = true
		LiBaoController.getInstance():callPayment(self.exchangeData.id)
	end
end

function InviteLibaoCell:onPayFinished()
    local libaoList = self.ctl:getAllInviteLibaoList()
    if not table.isNilOrEmpty(libaoList) then
        local sameGroupData = ModifyLibaoMgrInst:getSameGroupData(self.exchangeData, libaoList)
        if not table.isNilOrEmpty(sameGroupData) then
            local isHave,idx = table.find(sameGroupData, function(cur)
                return cur.id == self.exchangeData.id
            end)
            if isHave then
                self:resetData(sameGroupData[idx])
                return
            else
                self:refreshCell(sameGroupData[1])
                return
            end
        end
    end
    self.ctl:getInfoEvent():emit()
end

return InviteLibaoCell