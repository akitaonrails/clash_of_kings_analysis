-- @Author:fenghaibin 
-- @Date: 2022-03-07
-- @Description: 新手付费活动 主页面Cell

local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local NewUserPayCell = class("NewUserPayCell", function()
    return CCTableViewCell:new()
end)

function NewUserPayCell:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"NewUserPayCell.ccbi",0,nil,true,
    {'onClickCostBtn', 'onBtnGetAllRwd', 'onClickLibaoRwd', 'onClickTaskRwd'})
    self:initCell(param)
    return self
end

function NewUserPayCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.NewUserPay.NewUserPayMgr").getInstance()
    end
    return self.m_mgrIns
end

function NewUserPayCell:initCell(param)
    self.m_tabTag_ = 1012
    self.libalListNodeSize = self.ui.m_iconNode:getContentSize()
    self.rewardNodeSize = self.ui.m_iconNode1:getContentSize()
    self.ui.m_gotText1:setString(getLang('176038'))
    self.ui.m_gotText2:setString(getLang('176038'))
    self.ui.m_taskTitle:setString(getLang('52512221'))
    self.ui.m_allTaskTitle:setString(getLang('107508'))
    self.ui.m_buyDes:setString(getLang('52512230'))
    self:initAnimAndParNode()
    self:refreshUI(param)
end

--特殊特效动画在这里添加
function NewUserPayCell:initAnimAndParNode( )
   
    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_newPriceLabel ,hideNodeName = "m_newPriceLabel",parent = self.ui})
    
    for i = 0, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle1 = ParticleController:call("createParticle", resName)
        if particle1 then
            self.ui.m_parNode1:addChild(particle1)
            self.ui.m_parNode1:setVisible(false)
        end
        local particle2 = ParticleController:call("createParticle", resName)
        if particle2 then
            self.ui.m_parNode2:addChild(particle2)
            self.ui.m_parNode2:setVisible(false)
        end
    end
end

function NewUserPayCell:refreshUI(param)
    local info = param.params
    self.m_idx = param.index
    self.m_info = info
    local task = info.taskInfo[1]
    self.ui.m_taskDialog:setString(getLang(task.dialog, task.targetNum))
    self.ui.m_gotNode1:setVisible(task.isReward ~= '0')
    local hadDoneTask = atoi(task.processNum) >= atoi(task.targetNum)
    local canGetTaskReward = task.isReward == '0' and hadDoneTask
    self.ui.m_taskRedDot:setVisible(canGetTaskReward)
    self.ui.m_parNode1:setVisible(canGetTaskReward)
    self.ui.m_process1:setColor(hadDoneTask and cc.c3b(255,255,255) or cc.c3b(222,0,0))
    self.ui.m_process1:setString(task.processNum .. '/' .. task.targetNum)

    local exchangeId = info.buyExchangeId
    self.ui.m_gotNode2:setVisible(info.isGetExchangeReward ~= '0')
    if string.isNilOrEmpty(exchangeId) then
        exchangeId = info.exchangeArr[1].exchangeId
        self.ui.m_libaoTaskRedDot:setVisible(false)
        self.ui.m_parNode2:setVisible(false)
    else
        local canGetLibaoRwd = info.isGetExchangeReward == '0'
        self.ui.m_libaoTaskRedDot:setVisible(canGetLibaoRwd)
        self.ui.m_parNode2:setVisible(canGetLibaoRwd)
    end
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
    self:resetData(itemData)
    -- 选择tab
    self:refreshGroupTab()

    local canGetAll = not string.isNilOrEmpty(info.buyExchangeId) and atoi(task.processNum) >= atoi(task.targetNum) and info.isGetAllReward == '0'
    local btnStr = getLang('168526')
    if info.isGetAllReward == '1' then
        btnStr = getLang('176038')
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getAllRwdBtn, btnStr)
    self.ui.m_getAllRwdBtn:setEnabled( canGetAll )
end

function NewUserPayCell:refresh(param)
    self:refreshUI(param)
    self:setRwdShow(false)
end

function NewUserPayCell:resetData(itemData)
    if table.isNilOrEmpty(itemData) then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang('5600250'))
        return
    end
    local canBuy = string.isNilOrEmpty(self.m_info.buyExchangeId)
    self.ui.m_costBtn:setEnabled(canBuy)
    self.ui.m_buyDes:setVisible(canBuy)
    LibaoLocalizationController:parseBgSetting(itemData.id, itemData.para8)
    -- self.m_sameGroupData = ModifyLibaoMgrInst:getSameGroupData(itemData)
    self.m_sameGroupData = self:getMgrIns():getAllExchangeArrData(self.m_idx)

    self.exchangeData = itemData
    self.libaoId = itemData.id
    self.ui.m_titleLabel:setString(getLang(itemData.name))
    -- 52512239=购买{0}{1}次
    self.ui.m_libaoTaskDialog:setString(getLang('52512239', getLang(itemData.name), 1))
    local curProcess = canBuy and 0 or 1
    self.ui.m_process2:setString(curProcess .. '/1')
    self.ui.m_process2:setColor(canBuy and cc.c3b(222,0,0) or cc.c3b(255,255,255))
    self.ui.m_titleSpr:removeAllChildren()

    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    if canBuy then
        -- 支付价格
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.ui.m_newPriceLabel:setString(newPrice)

        if self.payButton then 
            local  bullionPrice = math.ceil(tonumber( itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 
    else
        self.ui.m_newPriceLabel:setString(getLang('681403'))
        if self.payButton then 
            self.payButton:setString(getLang('681403'),false)
        end 
    end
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
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_btnSprite, not canBuy)

    -- 奖励刷新
    self:refreshLibaoIcons(itemData)
    local exchangeArr = self.m_info.exchangeArr
    local arrInfo = table.find(exchangeArr, function(cur)
        return cur.exchangeId == itemData.id
    end)
    local rwdData = self:getMgrIns():getRewards(arrInfo.allReward)
    self:createIcons(rwdData.data, self.ui.m_iconNode1, self.rewardNodeSize)
    self.m_arrInfo = arrInfo
end

--对礼包底部”购买“按钮本地化
function NewUserPayCell:applyLiBaoBgBtnLocalization( )
    if not LibaoLocalizationController:isFuntionOpen() then
        return
    end

    

    local btnPic = LibaoLocalizationController:getBtnBg(self.libaoId)
    if self.ui.m_btnSprite and (btnPic ~= nil) and (btnPic ~= "") then
        self.ui.m_btnSprite:setSpriteFrame(CCLoadSprite:call("loadResource", btnPic))
         
    elseif self.ui.m_btnSprite then
        self.ui.m_btnSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "Btn_Buy_gold_new.png"))
    end

    local size =  self.ui.m_btnSprite:getContentSize()
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_btnSprite, 230, true)
end

function NewUserPayCell:refreshGroupTab(  )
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

function NewUserPayCell:isEnableGroupTabBtn(  )
    return not table.isNilOrEmpty(self.m_sameGroupData) and string.isNilOrEmpty(self.m_info.buyExchangeId)
end

function NewUserPayCell:handleBtnClick( tab_idx )
    local libaoData = self.m_sameGroupData[tab_idx]
    self:resetData(libaoData)
end

function NewUserPayCell:initExchangeInfo()
    local res = {}
    for k,v in ipairs(self.m_sameGroupData) do
        table.insert(res,LuaController:call("getDollarString", v.dollar, v.product_id))
    end
    return res
end

function NewUserPayCell:createIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 75
	local iconCellWidth = 90
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdIcons)
    local allChildren = rwdIcons:getContainer():getChildren()
    for _,v in ipairs(allChildren) do
        local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
        bg:setContentSize(cc.size(iconCellWidth, iconCellWidth / 4))
        bg:setScaleX(-1)
        bg:setAnchorPoint(ccp(1, 0))
        bg:setColor(cc.c3b(0,0,0))
        bg:setPosition(ccp(-iconCellWidth / 2 - 8, -iconCellWidth / 2 + 8))
        v.m_sprNode:addChild(bg)
    end
end

function NewUserPayCell:refreshLibaoIcons(itemData)
    local p_arr = string.splitNSep( itemData.item, "|;" )
    table.reverse(p_arr)
    local itemBlingNum = 0
    if itemData.para3 then 
        itemBlingNum = tonumber(itemData.para3) 
    end
    local itemsData = {}
    for k,v in ipairs(p_arr) do
        local isItemBling = false
        if itemBlingNum and k <= itemBlingNum then 
            isItemBling = true
        end
        local data = {
            type = v[3] or "7",
            value = {
                id = v[1],
                num = v[2] or "1"
            }
        }
        table.insert(itemsData,data)
    end
    self:createIcons(itemsData, self.ui.m_iconNode, self.libalListNodeSize)
end

-- 点击购买
function NewUserPayCell:onClickCostBtn( )
	if self.exchangeData then
        self.ui.m_costBtn:setEnabled(false)
		LiBaoController.getInstance():callPayment(self.exchangeData.id)
	end
end

function NewUserPayCell:onBtnGetAllRwd()
    if table.isNilOrEmpty(self.m_info) then
        return
    end
    local info = self.m_info
    local task = info.taskInfo[1]
    if not string.isNilOrEmpty(info.buyExchangeId) 
    and atoi(task.processNum) >= atoi(task.targetNum)
    and info.isGetAllReward == '0' then
        self:getMgrIns():reqGetReward( self.m_idx, 2, info.type)
    end
end

function NewUserPayCell:onClickLibaoRwd()
    if table.isNilOrEmpty(self.m_info) or not self.m_arrInfo then
        return
    end
    local info = self.m_info
    if info.isGetExchangeReward == '0' and not string.isNilOrEmpty(info.buyExchangeId) then
        self:getMgrIns():reqGetReward( self.m_idx, 1, info.type)
    else
        local rewardId = self.m_arrInfo.exchangeReward
        local rwd_data = self:getMgrIns():getRewards(rewardId)
        local view = Drequire("commonView.RewardListShowView"):create({reward = rwd_data.data})
        view:setRateBtnStatus(false)
        PopupViewController:addPopupView(view)
    end
end

function NewUserPayCell:onClickTaskRwd()
    if table.isNilOrEmpty(self.m_info) then
        return
    end
    local task = self.m_info.taskInfo[1]
    if task.isReward == '0' and atoi(task.processNum) >= atoi(task.targetNum) then
        self:getMgrIns():reqGetReward( self.m_idx, 0, task.taskType)
    else
        local rewardId = task.reward
        local rwd_data = self:getMgrIns():getRewards(rewardId)
        local view = Drequire("commonView.RewardListShowView"):create({reward = rwd_data.data})
        view:setRateBtnStatus(false)
        PopupViewController:addPopupView(view)
    end
end

function NewUserPayCell:setRwdShow( isShow )
    self.ui.m_iconNode:setVisible( isShow )
    self.ui.m_iconNode1:setVisible( isShow )
end

return NewUserPayCell