
local AlchemyWorkShopProduceCell = class("AlchemyWorkShopProduceCell", cc.TableViewCell)
local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()
local CELL_STATUS = AwsCtl.CELL_STATUS

function AlchemyWorkShopProduceCell:create()
	local view = AlchemyWorkShopProduceCell.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopProduceCell_ui"):create(view)
    view:initView()
	return view
end

function AlchemyWorkShopProduceCell:initView()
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

function AlchemyWorkShopProduceCell:refreshCell(info, idx)
    -- dump(info, "AlchemyWorkShopProduceCell", 10)
    self.m_info = info
    self.idx = idx
    self.cellType = info.cellType 
    self.ui.m_node1:setVisible(self.cellType == 0)
    self.ui.m_node2:setVisible(self.cellType == 1)
    self.cellData = {info.d_1, info.d_2}
    self.ui.m_nodeReward:removeAllChildren()
    self.ui.m_sprPipe1:setVisible(idx == 0)
    self.ui.m_sprPipe2:setVisible(idx ~= 0)
    self.ui.m_sprPipe3:setVisible(idx ~= 0)
    if self.cellType == 0 then
        for k=1, #self.cellData do
            local v_d = self.cellData[k]
            if not table.isNilOrEmpty(v_d) then
                self.ui["m_cellNode" .. k]:setVisible(true)
                local sf = utils.getSafeSpriteFrame(string.format("AWS_num_%d.png", idx*2+k), "blankFrame.png" )
                self.ui["m_sprNum" .. k]:setSpriteFrame(sf)
                local cellStatus = AwsCtl:getCellStatus(v_d)
                self:setDataByStatus(k, v_d, cellStatus) 
                self:updateTime(0)   
            else
                self.ui["m_cellNode" .. k]:setVisible(false)
            end
        end
    else -- 增加奖励
        self.ui.m_btnReceive:setVisible(false)
        if not string.isNilOrEmpty(info.extraRewards) then
            AwsCtl:addAlchemyItemNode(self.ui.m_nodeReward, info.extraRewards, 0, 0)
            self.ui.m_btnReceive:setVisible(true)
        end
    end
end

function AlchemyWorkShopProduceCell:setDataByStatus(index, data, cellStatus)
    self.ui["m_sprBg" .. index]:setVisible(false)
    self.ui["m_sprBgGray" .. index]:setVisible(false)
    self.ui["m_itemNode" .. index]:setVisible(false)
    self.ui["m_iconLock" .. index]:setVisible(false)
    self.ui["m_btnAdd" .. index]:setVisible(false)
    self.ui["m_lblTimeDes" .. index]:setString("") 
    self.ui["m_lblTime" .. index]:setString("") 
    self.ui["m_lblUnlock" .. index]:setString("") 
    self.ui["m_btnUnlock" .. index]:setVisible(false)
    self.ui["m_btnUnlock" .. index]:setEnabled(false)
    self.ui["m_btnClaim" .. index]:setVisible(false)
    self.ui["m_btnClaim" .. index]:setEnabled(false)
    self.ui["m_btnSelect" .. index]:setVisible(false)
    self.ui["m_btnGet" .. index]:setVisible(false)
    self.ui["m_btnClear" .. index]:setVisible(false)
    self.ui["m_timeNode" .. index]:setVisible(false)
    self.ui["m_nameBg" .. index]:setVisible(false)
    self.ui["m_aniNode"..index]:setVisible(false)
    self.ui["m_itemIcon"..index]:removeAllChildren()
    local itemObj = data.queue and data.queue.itemObj
    if cellStatus == CELL_STATUS.LOCK or cellStatus == CELL_STATUS.CAN_UNLOCK then
        self.ui["m_sprBgGray" .. index]:setVisible(true)
        self.ui["m_iconLock" .. index]:setVisible(true)
        if atoi(data.unlockNum) > 0 then
            self.ui["m_lblUnlock" .. index]:setString(getLang("672606", data.unlockNum))
        end
        local proficiencyStr = atoi(data.unlockProficiency) > 0 and (getLang("672607", data.unlockProficiency)) or ""
        self.ui["m_lblTimeDes" .. index]:setString(proficiencyStr)
        local proficiencyColor = atoi(data.proficiency) >= atoi(data.unlockProficiency) and cc.c3b(0, 255, 0) or cc.c3b(213, 45, 45) 
        self.ui["m_lblTimeDes" .. index]:setColor(proficiencyColor)
        local unlockColor = atoi(data.formulaNum) >= atoi(data.unlockNum) and cc.c3b(0, 255, 0) or cc.c3b(213, 45, 45) 
        self.ui["m_lblUnlock" .. index]:setColor(unlockColor)
        local lbunlockPosy = atoi(data.unlockProficiency) > 0 and -15 or 0
        self.ui["m_lblUnlock" .. index]:setPositionY(lbunlockPosy)
        self.ui["m_btnUnlock" .. index]:setVisible(true)
        self.ui["m_btnUnlock" .. index]:setEnabled(cellStatus == CELL_STATUS.CAN_UNLOCK)
    elseif cellStatus == CELL_STATUS.UNLOCK then
        self.ui["m_sprBg" .. index]:setVisible(true)
        self.ui["m_btnAdd" .. index]:setVisible(true)
        self.ui["m_btnSelect" .. index]:setVisible(true)
    elseif cellStatus == CELL_STATUS.CAN_MAKE then
        self.ui["m_sprBg" .. index]:setVisible(true)
        self.ui["m_itemNode" .. index]:setVisible(true)
        self.ui["m_btnClaim" .. index]:setVisible(true)
        self.ui["m_btnClaim" .. index]:setEnabled(true)
        self.ui["m_btnClear" .. index]:setVisible(true)
        if not table.isNilOrEmpty(itemObj) then
            AwsCtl:setFormulaRewardNode(self.ui["m_itemIcon"..index], itemObj.itemId, self.ui["m_numLabel"..index], self.ui["m_nameLabel"..index], itemObj.count)

            self.ui["m_nameBg" .. index]:setVisible(true)
            self.ui["m_timeNode" .. index]:setVisible(true)
            local formulaConfig = AwsCtl.model:getFormulaConfigById(itemObj.itemId)
            local _time = formulaConfig.time * itemObj.count
            self.ui["m_lblTime" .. index]:setString(format_time(_time)) 
        end
    elseif cellStatus == CELL_STATUS.MAKING then
        self.ui["m_sprBg" .. index]:setVisible(true)
        self.ui["m_itemNode" .. index]:setVisible(true)
        self.ui["m_btnClaim" .. index]:setVisible(true)

        if not table.isNilOrEmpty(itemObj) then
            AwsCtl:setFormulaRewardNode(self.ui["m_itemIcon"..index], itemObj.itemId, self.ui["m_numLabel"..index], self.ui["m_nameLabel"..index], itemObj.count)
            self.ui["m_timeNode" .. index]:setVisible(true)
            self.ui["m_nameBg" .. index]:setVisible(true)
            self.ui["m_aniNode"..index]:setVisible(true)
            self:playAniByName(self.ui["m_aniNode"..index],"sk_ljgfsmoke.atlas","sk_ljgfsmoke.json","animation",true)
        end
    elseif cellStatus == CELL_STATUS.FINISH then
        self.ui["m_sprBg" .. index]:setVisible(true)
        self.ui["m_itemNode" .. index]:setVisible(true)
        self.ui["m_btnGet" .. index]:setVisible(true)
        if not table.isNilOrEmpty(itemObj) then
            AwsCtl:setFormulaRewardNode(self.ui["m_itemIcon"..index], itemObj.itemId, self.ui["m_numLabel"..index], self.ui["m_nameLabel"..index], itemObj.count)
            self.ui["m_nameBg" .. index]:setVisible(true)
        end
    end
end

function AlchemyWorkShopProduceCell:playAniByName(pNode,atlasName,jsonName,aniName,loopState)
	pNode:removeAllChildren()
	pNode:setVisible(true)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. atlasName
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then  
			pNode:addChild(animationObj)
        	animationObj:setAnimation(0, aniName, loopState)  
            return animationObj
        end
    end
    return nil
end

function AlchemyWorkShopProduceCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self.ui.m_picBG1, x, y) then
        return true
    end
    return false
end

function AlchemyWorkShopProduceCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function AlchemyWorkShopProduceCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
end

function AlchemyWorkShopProduceCell:onClickUnlock(pSender, event)
    local tag = pSender:getTag()
    local qid = self.idx*2 + tag
	AwsCtl:reqQueueExpansion(qid)
end

function AlchemyWorkShopProduceCell:onClickClaim(pSender, event)
	local tag = pSender:getTag()
    local qid = self.idx*2 + tag
    local queueData = self.cellData[tag] and self.cellData[tag].queue
    if queueData and queueData.itemObj and queueData.itemObj.itemId then
        local formulaId = queueData.itemObj.itemId
        local num = queueData.itemObj.count or 1
        AwsCtl:reqMakeFormula(formulaId, qid, num)
        self.ui["m_btnClaim" .. tag]:setEnabled(false)
    end
end

function AlchemyWorkShopProduceCell:onClickSelect(pSender, event)
	local tag = pSender:getTag()
    local qid = self.idx*2 + tag
    gNotifierCenter:trigger("AlchemyWorkShopProduceView:openFormula", qid)
end

function AlchemyWorkShopProduceCell:onClickGet(pSender, event)
	local tag = pSender:getTag()
    local queueData = self.cellData[tag] and self.cellData[tag].queue
    if queueData then
        AwsCtl:reqFinish(queueData.uuid)
    end
end

function AlchemyWorkShopProduceCell:onClickReceive(pSender, event)
	AwsCtl:reqReceive()
end

function AlchemyWorkShopProduceCell:onClickClear(pSender, event)
	local tag = pSender:getTag()
    local queueData = self.cellData[tag] and self.cellData[tag].queue
    if not queueData then
        return
    end
    local params = {
        qid = queueData.qid,
    }
	gNotifierCenter:trigger("AlchemyWorkShopProduceView:unSelectFomula", params)
end

function AlchemyWorkShopProduceCell:updateTime()
    if self.cellType == 0 then
        for k=1, #self.cellData do
            local v_d = self.cellData[k]
            if not table.isNilOrEmpty(v_d) then
                local cellStatus = AwsCtl:getCellStatus(v_d)
                if cellStatus == CELL_STATUS.MAKING then
                    local now = WorldController:call("getInstance"):call("getTime")
                    local leftTime = atoi(v_d.queue.updateTime) - now 
                    if leftTime > 0 then
                        self.ui["m_lblTime" .. k]:setString(CC_SECTOA(leftTime/1000))
                    else
                        cellStatus = CELL_STATUS.FINISH
                        self:setDataByStatus(k, v_d, cellStatus)
                    end
                elseif cellStatus == CELL_STATUS.FINISH then
                    self:setDataByStatus(k, v_d, cellStatus)  
                end  
            end
        end
    end
end

function AlchemyWorkShopProduceCell:onEnter()
	local function update(dt) self:updateTime(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function AlchemyWorkShopProduceCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

return AlchemyWorkShopProduceCell
