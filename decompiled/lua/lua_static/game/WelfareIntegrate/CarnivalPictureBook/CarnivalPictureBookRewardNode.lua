-- 狂欢绘本奖励node

local CarnivalPictureBookRewardNode = class("CarnivalPictureBookRewardNode", function()
    return cc.Layer:create()
end)

function CarnivalPictureBookRewardNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "CarnivalPictureBookRewardNode.ccbi", 0, nil, true,
    nil)
    self:initNode()
end

function CarnivalPictureBookRewardNode:refreshCell( info, idx )
    self.idx = idx
    self.isReceive = info.isReceive == "1"
    self.ui.m_spCheck1:setVisible(self.isReceive)
    self.ui.m_progressTxt:setString(idx+1)
    self.ui.m_progress:setVisible(self.cpbCtl.sectionProcess1 >= idx+1)
    self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
    self.showRw = self.isReceive or self.cpbCtl.sectionProcess1 < idx+1
    self.ui.m_hotParticle:removeAllChildren()
    if not self.showRw then 
        for j=0,2 do
            local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
            particle:setScale(1.05)
            self.ui.m_hotParticle:addChild(particle, -1)
        end
    end
    -- self.ui.m_sprRwPot:setVisible(not self.showRw)
    self.showMutilRw = false
    self.mutilRwTbl = {}
     
    XEvtTimer:getRewardById(info.reward, function(rwdData)
		if #rwdData == 1 then
			local data = rwdData[1]
			local itemData = {}
			itemData.type = 0
			itemData.itemId = data.value.id
			itemData.desScale = 1
			itemData.num = atoi(data.value.num)
			LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 85, nil, self.ui.m_iconNumLabel, nil, self.showRw)
        elseif #rwdData > 1 then
            self.showMutilRw = true
            self.mutilRwTbl = rwdData
            self.ui.m_iconNumLabel:setString("x1")
            local spr = CCLoadSprite:createSprite("item302.png")
            self.ui.m_iconSpNode:addChild(spr)
            self.showMutilRw = true
		end
	end)
end

function CarnivalPictureBookRewardNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.cpbCtl = require("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookController"):getInstance()
end

function CarnivalPictureBookRewardNode:onTouchBegan(x, y)
    self.touchType = nil
    self.m_touchPos = ccp(x, y)
    if touchInside(self.ui.m_bg1, x, y) then
        self.touchType = 1
        self.m_isMove = false
    end
    return true
end

function CarnivalPictureBookRewardNode:onTouchMoved(x, y)
    if isTouchInside(self.ui.m_bg1, x, y) then
		local dis = math.abs(self.m_touchPos.x - x)
		if dis > 10 then
    		self.m_isMove = true
    	end
    end
end

function CarnivalPictureBookRewardNode:onTouchEnded(x, y)
    if self.touchType == 1 and self.m_isMove == false then
        if self.showMutilRw then
            if not self.showRw then
                self.cpbCtl:reqReward(1, self.idx)
            else
                local view = Drequire("commonView.RewardListShowView"):create({
                    reward = self.mutilRwTbl,
                    callBack = nil,
                    titleName = getLang("105055"),
                    btnName = getLang("105260"),
                })
                PopupViewController:addPopupView(view)
            end
        else
            if not self.showRw then
                self.cpbCtl:reqReward(1, self.idx)
            end
        end
    end
end

return CarnivalPictureBookRewardNode