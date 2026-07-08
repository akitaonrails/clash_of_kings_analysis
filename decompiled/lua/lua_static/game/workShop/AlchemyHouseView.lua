local AlchemyHouseView = class("AlchemyHouseView",function()
    return PopupBaseView:create() 
end)

function AlchemyHouseView:create()
    local view = AlchemyHouseView.new()
    Drequire("game.workShop.AlchemyHouseView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function AlchemyHouseView:initView()
    if FunOpenController:isUnlock("fun_alchemy", true) == false then
        return false
    end
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.ui.m_titleTxt:setString(getLang("9711222"))

    CCLoadSprite:call("loadDynamicResourceByName", "alchemyHouse_face")
    self.ctl = require("game.workShop.AlchemyHouseController").getInstance()

    self.m_batchSmeltOpen = self.ctl:isBatchSmeltOpen()
    self.ui.m_sliderNode:setVisible(self.m_batchSmeltOpen)

    if self.m_batchSmeltOpen then
        self.m_smeltLimit = math.max(1, atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config", "alchemy_house_batch_limit", "k1")))
        self.m_curSmeltCount = 0
        self.m_maxSmeltCount = 0
        self.m_sliderMin = 0
        self:initEditBox()
        self:initSlider()
    end

    self.modelData = {}--列表数据
    self.speToolsData = {}
    local speToolsData = self.ctl:getSpeToolsData()--特殊道具信息
    for i=1,#speToolsData,5 do
        local cell = {}
        for j=i,5 do
            if j>#speToolsData then
                break
            end
            cell[#cell+1] = speToolsData[j]
        end
        self.speToolsData[#self.speToolsData+1] = {cellData=cell}
    end
    self.multipleCost = 1 --基础消耗倍率
    self.speToolId = "" --过滤低品质模型的道具id
    self.ctl:reqBaseData()
    self.ui.m_modelTable._saveOriginOffset = true
    self.waitLock = false
    if CCCommonUtilsForLua:isFunOpenByKey("smelt_special_goods") then
        self.ui.m_speNode:setVisible(false)
    end
    return true
end

function AlchemyHouseView:initEditBox()
    --文本框
    local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
    self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
    self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox:setFontSize(22)
    self.m_editBox:setFontColor(cc.c3b(255,255,255))
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox:setPlaceHolder("1")

    if self.m_maxSmeltCount <= 0 then
        self.m_editBox:setPlaceHolder("0")
    end

    self.m_editLastTime = "0"--控制数字输出
    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            -- sender:selectedAll() --光标进入，选中全部内容
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用			
            if self.m_editBox:getText() ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxSmeltCount), self.m_sliderMin)
                self.m_curSmeltCount = num
                self.m_controlSlider:setValue(self.m_curNum)
            end
        elseif tostring(pSender) == "changed" then
            if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
                self.m_editBox:setText(self.m_editLastTime)
            end
            self.m_editLastTime = self.m_editBox:getText()
            -- 输入内容改变时调用		
            if tonumber(self.m_editBox:getText()) ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxSmeltCount), self.m_sliderMin)
                self.m_editBox:setText(num)
                self.m_curSmeltCount = num
                self.m_controlSlider:setValue(self.m_curNum)
            end
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    self.ui.m_editNode:addChild(self.m_editBox)
end

function AlchemyHouseView:initSlider()
    --滑动条
    local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png")
    local progImg = CCLoadSprite:createSprite( "PRO_lvse.png") 
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    m_sliderBg:setContentSize(self.ui.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
    self.m_controlSlider = CCSliderBar:call("createSlider", m_sliderBg, progImg, thunmImg) 
    self.m_controlSlider:call("setProgressScaleX", 220 / progImg:getContentSize().width)
    self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
    self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2, self.ui.m_barNode:getContentSize().height / 2))
    self.m_controlSlider:setEnabled( true )
    self.m_controlSlider:setMinimumValue( 1 )
    self.m_controlSlider:setMaximumValue(atoi(self.m_maxSmeltCount))

    --注册
    local function valueChanged(pSender)
        if nil == pSender then
            return
        end
        local pControl = pSender
        local changedInt = math.ceil(pControl:getValue())
        if changedInt > self.m_maxSmeltCount then
            changedInt = self.m_maxSmeltCount
        end
        self.m_editBox:setText(tostring(changedInt))
        self.m_curSmeltCount = changedInt
        self:updateCostLabel()
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.ui.m_barNode:addChild(self.m_controlSlider)
    self.ui.m_numMaxText:setString("/"..tostring(self.m_maxSmeltCount))
end

function AlchemyHouseView:onSubClick()
    local sliderValue = self.m_controlSlider:getValue() - 1
    sliderValue = math.max(self.m_sliderMin, sliderValue)
    self.m_curSmeltCount = sliderValue
    self.m_controlSlider:setValue(sliderValue)
end

function AlchemyHouseView:onAddClick()
    local sliderValue = self.m_controlSlider:getValue() + 1
    sliderValue = math.min(self.m_maxSmeltCount, sliderValue)
    self.m_curSmeltCount = sliderValue
    self.m_controlSlider:setValue(sliderValue)
end

function AlchemyHouseView:updateMaxSmeltCount()
    self.m_sliderMin = 1
    self.m_editBox:setPlaceHolder("1")

    self.m_controlSlider:setMaximumValue(atoi(self.m_maxSmeltCount))
    self.m_controlSlider:setValue(self.m_maxSmeltCount)
    self.ui.m_numMaxText:setString("/"..tostring(self.m_maxSmeltCount))
end

function AlchemyHouseView:onTouchBegan(x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        return true
    end
    if self.waitLock and isTouchInside(self.ui.m_waitLayer,x,y) then
        return true
    end
end

function AlchemyHouseView:onTouchMoved(x,y)

end

function AlchemyHouseView:onTouchEnded(x,y)
end

function AlchemyHouseView:onEnter()
    self:onRefreshView()
    -- self:setTitleName(getLang("9711222"))
    if self.isOpenStarView and self.openStarIndex then
        local typeInfo = self.modelData[self.selectIndex]
        local info = clone(typeInfo.modelArr[self.openStarIndex])
        info.index = self.selectIndex
        local view = Drequire("game.workShop.AlchemyModelStarView"):create(info)
        PopupViewController:addPopupView(view)
        self.isOpenStarView = false
        self.openStarIndex = nil
    end
    registerScriptObserver(self,self.onRefreshView,"msg.AlchemyHouseView.refresh")
    registerScriptObserver(self,self.setOpenModelStarIndex,"msg.AlchemyHouseView.recordIndex")
    registerScriptObserver(self,self.outPutSuccess,"msg.AlchemyHouseView.outPutSuccess")
    registerScriptObserver(self,self.updateSpeToolId,"msg.AlchemyHouseView.updateSpeToolId") 
end

function AlchemyHouseView:onExit()
    unregisterScriptObserver(self,"msg.AlchemyHouseView.refresh")
    unregisterScriptObserver(self,"msg.AlchemyHouseView.recordIndex")
    unregisterScriptObserver(self,"msg.AlchemyHouseView.outPutSuccess")
    unregisterScriptObserver(self,"msg.AlchemyHouseView.updateSpeToolId")
end

function AlchemyHouseView:onRefreshView()
    self.modelData = self.ctl:getModelBaseData()
    if not next(self.modelData) then
        return
    end
    if self.modelData then
        if not self.selectIndex then --默认选择第一个
            self.selectIndex = 1
        end
        for k,v in pairs(self.modelData) do
            v.parent = self
        end        
        self.ui:setTableViewDataSource("m_modelTable",self.modelData)        
    end
    self:setNeedCostGoods()
end

function AlchemyHouseView:getOnSelectedIndex()
    return self.selectIndex
end

function AlchemyHouseView:updateSelectedGoods(index)
    if self.selectIndex == index then
        return
    end
    self.speToolId = ""
    self.ui.m_speToolsNode:removeAllChildren()
    self.multipleCost = 1
    self.selectIndex = index
    self.ui:setTableViewDataSource("m_modelTable",self.modelData)
    self:setNeedCostGoods()
end

--点击加倍/循环
function AlchemyHouseView:onClickAddMultiple( )
    if self.waitLock or not self.selectIndex then
        return
    end
    local modelType = self.modelData[self.selectIndex]
    local modelArr = modelType.modelArr
    local type = modelType.type
    local releaseCount = modelType:getUnLockCount()
    local multipleTbl = self.ctl:getModelTypeRateInfo(type,releaseCount)
    table.sort( multipleTbl, function(a,b) return a < b end )
    for i=1,#multipleTbl do
        local rate = multipleTbl[i]
        if self.multipleCost < rate then
            self.multipleCost = rate
            break
        elseif self.multipleCost == rate and i == #multipleTbl then --循环回去
            self.multipleCost = multipleTbl[1]
            break
        end
    end    
    self.ui:setTableViewDataSource("m_modelTable",self.modelData)
    self:setNeedCostGoods()
end

--点击放入特殊道具
function AlchemyHouseView:onClickPutSpecialTool()
    if self.waitLock then
        return
    end
    --黑曜石道具
    local stoneOk = false
    local modelType = self.modelData[self.selectIndex]
    local releaseCount = modelType:getUnLockCount()
    for k,v in pairs(self.speToolsData) do
        for _,cell in pairs(v.cellData or {}) do
            if cell.effNum < releaseCount then
                stoneOk = true
                break
            end
        end
    end
    if stoneOk == true then
		local layer = Drequire("game.workShop.AlchemyStoneSelectView"):create(self.speToolsData,releaseCount,self.speToolId)
        layer:setTag(1)
        self.ui.m_speToolsNode:removeChildByTag(1)
        self.ui.m_speToolsNode:addChild(layer)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("650223"))
	end
end

function AlchemyHouseView:updateSpeToolId(ref)
    if not ref then
        self.speToolId = ""
        self.ui.m_speToolsNode:removeAllChildren()
    else
        local id = ref:getCString()
        local itemData = { type = 0, itemId = id, num=0 }            
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_speToolsNode, 80, nil, nil, nil, true)
        self.speToolId = id
    end    
    self.ui:setTableViewDataSource("m_modelTable",self.modelData)    
end

--点击锻造
function AlchemyHouseView:onClickMake( )    
    if self.waitLock then
        return
    end
    if self.offsetY then
        self.ui.m_modelTable:setContentOffset(ccp(0,230*(self.offsetY-#self.modelData+1)))
    end
    self.ui.m_makeBtn:setEnabled(false)
    self.speToolId = ""
    self.ui.m_speToolsNode:removeAllChildren()
    if self.selectIndex then
        local params = {
            type = self.modelData[self.selectIndex].type,
            multiple = self.multipleCost,
            hideItemId = self.speToolId,
        }
        
        if self.m_batchSmeltOpen then
            params.count = self.m_curSmeltCount
        end
        self.ctl:reqMakeGoodsByParams(params)
    end
end

--计算各个模型概率
function AlchemyHouseView:getModelRateByType(type)
    return self.ctl:getModelRateByType(type,self.multipleCost,self.speToolId)
end

function AlchemyHouseView:updateCostLabel()
    local type = self.modelData[self.selectIndex].type
    local costInfo = self.ctl:getNeedGoodsInfoByTypeAndMult(type,self.multipleCost)
    local count = 1
    for k,v in pairs(costInfo) do
        local goodsId = v.id
        local num = v.num * self.m_curSmeltCount
        local toolInfo = ToolController:call("getToolInfoForLua",goodsId)
        local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
        self.ui["m_costLabel"..count]:setString(CC_ITOA_K(num).."/"..CC_ITOA_K(cnt))
        if cnt < num then
            self.lock = true
            self.ui["m_costLabel"..count]:setColor(cc.c3b(222,22,22))
        else
            self.ui["m_costLabel"..count]:setColor(cc.c3b(222,222,222))
        end
        count = count + 1
    end
end

--设置需要消耗的道具信息
function AlchemyHouseView:setNeedCostGoods()
    self.lock = false
    local type = self.modelData[self.selectIndex].type
    local costInfo = self.ctl:getNeedGoodsInfoByTypeAndMult(type,self.multipleCost)
    local count = 1

    self.m_maxSmeltCount = nil -- self.m_smeltLimit
    self.m_curSmeltCount = 1
    for k,v in pairs(costInfo) do
        self.ui["m_picNode"..count]:removeAllChildren()
        local goodsId = v.id
        local num = v.num
        local toolInfo = ToolController:call("getToolInfoForLua",goodsId)
        local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
        local itemData = { type = 0, itemId = goodsId, num=num }            
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_picNode"..count], 80, nil, self.ui["m_costLabel"..count], nil, true)
        -- CCCommonUtilsForLua:call("createGoodsIcon", goodsId, self.ui["m_picNode"..count], CCSizeMake(80, 80))

        if self.m_batchSmeltOpen then
            local tempCount = math.floor(cnt/num)
            if not self.m_maxSmeltCount or tempCount < self.m_maxSmeltCount then
                self.m_maxSmeltCount = tempCount
            end
        else
            self.ui["m_costLabel"..count]:setString(CC_ITOA_K(num).."/"..CC_ITOA_K(cnt))
            if cnt < num then
                self.lock = true
                self.ui["m_costLabel"..count]:setColor(cc.c3b(222,22,22))
            else
                self.ui["m_costLabel"..count]:setColor(cc.c3b(222,222,222))
            end
        end

        count = count + 1
    end

    if self.m_batchSmeltOpen then
        self.m_maxSmeltCount = math.min(self.m_smeltLimit, self.m_maxSmeltCount or 0)
        self:updateMaxSmeltCount()
        self:updateCostLabel()
    end

    --至少有一个已经解锁的才能锻造
    local releaseCount = self.modelData[self.selectIndex]:getUnLockCount()   
    if releaseCount < 1 then
        self.lock = true
    end
    if self.lock then
        self.ui.m_makeBtn:setEnabled(false)
    else
        self.ui.m_makeBtn:setEnabled(true)
    end
    self.ui.m_adjustLabel:setString("X"..self.multipleCost)
    local typeTitle = self.modelData[self.selectIndex]:getModelTitle()
    self.ui.m_costTitle:setString(getLang(typeTitle))
end

--记录打开模型升级界面索引
function AlchemyHouseView:setOpenModelStarIndex(ref)
    if ref then
        local index = ref:getValue()
        self.isOpenStarView = true
        self.openStarIndex = index
    else
        self.isOpenStarView = false
        self.openStarIndex = nil
    end
end

function AlchemyHouseView:outPutSuccess()
    self.speToolId = ""
    self.ui.m_specialIcon:removeAllChildren()
    self.modelData = self.ctl:getModelBaseData()
    if self.modelData then
        if not self.selectIndex then --默认选择第一个
            self.selectIndex = 1
        end
        for k,v in pairs(self.modelData) do
            v.parent = self
        end
        self.ui:setTableViewDataSource("m_modelTable",self.modelData)        
    end
    self:showAni()
    self:setNeedCostGoods()
end

function AlchemyHouseView:showAni()
    local startIndex = 1
    local flip = cc.CallFunc:create(
        function()
            startIndex = math.min( startIndex,4 )
            self.ui["materialNode"..startIndex]:stopAllActions()
            self.ui["materialNode"..startIndex]:setScaleX(1)
            local scale_to = cc.ScaleTo:create(0.40,-1,1)
            local scale_back = cc.ScaleTo:create(0.05,1,1)
            local flipAni = cc.Sequence:create(scale_to,scale_back)
            self.ui["materialNode"..startIndex]:runAction(flipAni)
            startIndex = startIndex + 1
        end
    )
    self:stopAllActions()
    local seq = cc.Sequence:create(flip,cc.DelayTime:create(0.25))   
    self:runAction(cc.Repeat:create(seq, 4))
end

function AlchemyHouseView:recordListOffset(index)
    self.offsetY = index
end

function AlchemyHouseView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45304")
end

return AlchemyHouseView