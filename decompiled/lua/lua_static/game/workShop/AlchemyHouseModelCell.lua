local AlchemyHouseModelCell = class("AlchemyHouseModelCell",function ()
    return CCTableViewCell:new()
end)
local column = 5 --一列5个cell
local aniMovePosTbl = {
    [1] = ccp(64,97),
    [2] = ccp(187,97),
    [3] = ccp(310,97),
    [4] = ccp(434,97),
    [5] = ccp(557,97),
}

function AlchemyHouseModelCell:create()
    local cell = AlchemyHouseModelCell.new()
    Drequire("game.workShop.AlchemyHouseModelCell_ui"):create(cell)
    cell:registerEvent()
    return cell
end

function AlchemyHouseModelCell:registerEvent()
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
    self.ui.m_touchLayer:setSwallowsTouches(false)
    local params = {}
    params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    params.scale = 2
    self.ui.m_particleNode:addChild(createParticlesNode(params))
    for j=0,2 do
        local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
        particle:setScale(1.2)
        self.ui.m_particleNode:addChild(particle, -1)
    end

    self.m_batchSmeltOpen = require("game.workShop.AlchemyHouseController").getInstance():isBatchSmeltOpen()
end

function AlchemyHouseModelCell:onTouchBegan(x,y)
    self.onTouch = nil
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = ccp(x,y)
    end
    self.onTouchIndex = -1
    if self.selected then
        for i=1,column do
            if isTouchInside(self.ui["m_modelNode"..i],x,y) then
                self.onTouchIndex = i
            end        
        end
    end
    return true
end

function AlchemyHouseModelCell:onTouchMoved(x,y)
end

function AlchemyHouseModelCell:onTouchEnded(x,y)
    if type(x) ~= "number" then
        return
    end
    if self.onTouch and ccpDistance(self.onTouch, cc.p(x, y)) < 10 and isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = nil
        self.parent:updateSelectedGoods(self.index)
    end   
    if self.onTouchIndex > 0 then
        for i=1,column do
            if isTouchInside(self.ui["m_modelNode"..i],x,y) and self.onTouchIndex == i then
                self:onClickNodeByIndex(i)               
            end        
        end
    end
end

function AlchemyHouseModelCell:onEnter()
    registerScriptObserver(self,self.outPutSuccess,"msg.AlchemyHouseModelCell.outPutSuccess")
end

function AlchemyHouseModelCell:onExit()
    unregisterScriptObserver(self,"msg.AlchemyHouseModelCell.outPutSuccess")
    if self.selected then        
        self.parent:recordListOffset(self.index)
    end
end

function AlchemyHouseModelCell:initCellProp()
    self.ui["m_splitText"]:setString("")
    self.ui.m_particleNode:setVisible(false)
    for i=1,column do
        self.ui["m_picNode"..i]:removeAllChildren()
        self.ui["m_modelName"..i]:setString("")
        self.ui["m_unlockLabel"..i]:setString("")
        for j=1,3 do
            self.ui["m_starSpr"..i.."_"..j]:setVisible(false)
        end
    end
end

function AlchemyHouseModelCell:refreshCell(info,idx)
    self:initCellProp()
    -- dump(info,"hxq AlchemyHouseModelCell:refreshCell info is ")
    self.m_info = info
    self.type = info.type
    self.parent = info.parent
    local parentIndex = self.parent:getOnSelectedIndex()
    self.index = idx + 1
    if self.index == parentIndex then
        self:setSelectedState(true)
    else
        self:setSelectedState(false)
    end
    local titleBG = info:getTitleBG()
    local titleIcon = info:getTitleIcon()
    local sf = CCLoadSprite:call("getSF",titleBG..".png")
    if sf then
        self.ui.m_titleBGSpr:setSpriteFrame(sf)
    end
    sf = CCLoadSprite:call("getSF",titleIcon..".png")
    if sf then
        self.ui.m_titleIcon:setSpriteFrame(sf)
        for i=1,column do
            self.ui["m_typeIcon"..i]:setSpriteFrame(sf)
        end
    end
    local title = info:getModelTitle()
    self.ui.m_splitText:setString(getLang(title))
    self:setModelInfo()

end

function AlchemyHouseModelCell:setModelInfo()
    local modelArr = self.m_info.modelArr
    for i=1,#modelArr do
        local info = modelArr[i]
        info.costGoodsLock = nil
        info.prevCondictionLock = nil
        info.methodGetId = nil
        local goodsId = info.goodsId
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui["m_picNode"..i], CCSizeMake(80, 80))
        local name = info.vlaue_dialog
        local value = info.intensify_vlaue or ""        
        self.ui["m_modelName"..i]:setString(string.format( "+%d%%",value))
        if info.unlock then
            self.ui["m_unLockNode"..i]:setVisible(true)
            self.ui["m_picNode"..i]:removeChildByTag(GOODS_ICON_TAG)
            self.ui["m_starNode"..i]:setVisible(false)
            local unlockInfo = info:getUnlockCondictions()
            --道具消耗
            if unlockInfo.costGoods then
                for k,v in pairs(unlockInfo.costGoods) do
                    local toolInfo = ToolController:call("getToolInfoForLua",v.id)
                    local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
                    if cnt < v.num then
                        self.ui["m_unlockLabel"..i]:setString(getLang("9711401"))
                        info.costGoodsLock = true --存下来，避免点击时再做解析
                        info.methodGetId = v.id
                        break
                    end
                end
                if not info.costGoodsLock then
                    self.ui["m_unlockLabel"..i]:setString(getLang("9700208"))
                end
            end

            --前置条件
            if unlockInfo.prevCondiction then
                local prev = unlockInfo.prevCondiction
                local type = prev.type
                local color = tonumber(prev.color)
                local star = tonumber(prev.star)
                local checkOK = true
                for k,v in pairs(self.m_info.modelArr) do
                    if v.color == color then
                        checkOK = v.star >= star and (not v.unlock)
                        break
                    end
                end
                if not checkOK then
                    info.prevCondictionLock = true --存下来，避免点击时再做解析
                    self.ui["m_unlockLabel"..i]:setString("")
                end
            end            
        else
            self.ui["m_unLockNode"..i]:setVisible(false)
            self.ui["m_starNode"..i]:setVisible(true)
        end
        local star = tonumber(info.star)
        for j=1,star do
            self.ui["m_starSpr"..i.."_"..j]:setVisible(true)
        end        
    end

end

function AlchemyHouseModelCell:setSelectedState(state)
    if self.selected ~= state then
        self.selected = state        
        self.ui.m_selectedBG:setVisible(state)
        local namePos_y = state and -63 or -70
        local propPos_y = state and -94 or -70
        for i=1,column do
            self.ui["m_modelNameNode"..i]:setVisible(state)
            self.ui["m_propNode"..i]:setVisible(state)
            self.ui["m_modelNameNode"..i]:setPositionY(namePos_y)
            self.ui["m_propNode"..i]:setPositionY(propPos_y)
        end
    end
    if self.selected then
        self.parent.offsetY = nil
        local rateTbl = self.parent:getModelRateByType(self.type)
        -- dump(rateTbl,"hxq rateTbl is ")
        for i=1,#rateTbl do
            local info = self.m_info.modelArr[i]
            if info.unlock then
                rateTbl[i] = 0
            end
            self.ui["m_progressLabel"..i]:setString(string.format( "%.1f%%",rateTbl[i]))
        end
    end
end

function AlchemyHouseModelCell:onClickNodeByIndex(index)
    local info = self.m_info.modelArr[index]
    if info then
        if info.unlock then
            --前置条件
            if info.prevCondictionLock then
                LuaController:flyHint("", "", getLang("9711373"))
                return
            end 
            if info.costGoodsLock and info.methodGetId then
                local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                PopupViewController:call("addPopupView", ItemGetMethodView:create(info.methodGetId))
                return
            end

            local unlockInfo = info:getUnlockCondictions()            
            --道具消耗
            if unlockInfo.costGoods then
                local txt = ""
                for k,v in pairs(unlockInfo.costGoods) do
                    local dialogId = CCCommonUtilsForLua:getPropByIdGroup("goods",tostring(v.id),"name")
                    txt = txt..getLang(dialogId).." x"..v.num
                end
                local function fun()
                    require("game.workShop.AlchemyHouseController").getInstance():reqUnlockModelByTypeAndColor(self.type,info.color)
                end
                local tip = getLang("9711372",txt)
                YesNoDialog:call("show", tip, cc.CallFunc:create(fun))
            end
        else
            local param = clone(info)
            param.index = index        
            local view = Drequire("game.workShop.AlchemyModelStarView"):create(param)
            PopupViewController:addPopupView(view)
        end
    end
end

function AlchemyHouseModelCell:outPutSuccess(dict)
    local tbl = dictToLuaTable(dict)
    local type = tostring(tbl.type)
    local color = tonumber(tbl.color)
    if self.m_batchSmeltOpen and tbl.array and #tbl.array > 0 then
        local firstReward = tbl.array[1]
        type = tostring(firstReward.type)
        color = tonumber(firstReward.color)
    end
    
    if type ~= self.type then
        return
    end

    local count = 1
    for k,v in pairs(self.m_info.modelArr) do
        if v.color == color then
            break
        end
        count = count + 1
    end
    local starIndex = 1--math.random(1,5) 起点不随机了
    local loopCount = 0
    for k,v in pairs(self.m_info.modelArr) do
        if not v.unlock then
            loopCount = loopCount + 1
        end
    end
    self.parent.waitLock = true --防止玩家在播放期间滑动控件
    self:showAni(starIndex,count,tbl,loopCount)
end

--点击制造后播放动画 i:startIndex j:endIndex loopCount:已解锁的数量，仅在已解锁的cell上播放
function AlchemyHouseModelCell:showAni(i,j,tbl,loopCount)
    --起始位置随机，动作设计:每隔0.1秒切换下一个
    --动作线性
    if i > loopCount then i = loopCount end
    if j > loopCount then j = loopCount end
    self.ui.m_particleNode:stopAllActions()
    self.ui.m_particleNode:setPosition(aniMovePosTbl[i]) --初始位置调整    
    local disTril = j <= i and j+loopCount-i or j-i
    local times = disTril + loopCount*6 --滚动轮数
    local nextPos = i
    --移动特效node  
    local moveParNode = cc.CallFunc:create(
        function()
            nextPos = nextPos ~= loopCount and nextPos + 1 or 1
            self.ui.m_particleNode:setPosition(aniMovePosTbl[nextPos])
        end
    )
    local seq = cc.Sequence:create(cc.DelayTime:create(0.1),moveParNode)
    local call1 = cc.CallFunc:create(
        function()
            self.ui.m_particleNode:setVisible(true)
        end
    )
    --循环移动结束,展示结果
    local call2 = cc.CallFunc:create(
        function()
            self.ui.m_particleNode:setPosition(aniMovePosTbl[j])
            local shake = CCShake:call("createWithStrength", 0.4, 12, 12)
            local scale_to = cc.ScaleTo:create(0.8,1.3,1.3)
            local scale_back = cc.ScaleTo:create(0.2,1,1)
            self.ui["m_picNode"..j]:runAction(cc.Sequence:create(cc.Spawn:create(shake,scale_to),scale_back))
        end
    )
    local call3 = cc.CallFunc:create(
        function()
            self.parent.waitLock = false
            self:showGetOutPut(tbl)
        end
    )
    local seq2 = cc.Sequence:create(cc.DelayTime:create(1.0),call1,cc.EaseSineIn:create(cc.Repeat:create(seq, times)),call2,cc.DelayTime:create(1.8),call3)
    self.ui.m_particleNode:runAction(seq2)
end

function AlchemyHouseModelCell:showGetOutPut(tbl)
    local allRewards = {}
    if self.m_batchSmeltOpen then
        for _, reward in ipairs(tbl.array) do
            if reward.itemObj then
                reward.itemObj.value.rewardAdd = atoi(reward.count)
                reward.itemObj.value.id = reward.itemObj.value.itemId
                allRewards[#allRewards + 1] = reward.itemObj
            end
        end
    else
        if tbl.itemObj then
            tbl.itemObj.value.rewardAdd = 1
            tbl.itemObj.value.id = tbl.itemObj.value.itemId
            allRewards[#allRewards + 1] = tbl.itemObj
        end
    end
    local function callBack()
        self.ui.m_particleNode:setVisible(false)
        createTableFlyReward(allRewards)
    end
    Drequire("game.CommonPopup.RewardShowAndGetView")
	local view = RewardShowAndGetView.create(allRewards, getLang("9200137"))
	if not view then 
		return 
    end
    callBack()
    PopupViewController:call("addPopupView", view)
end

return AlchemyHouseModelCell