--月光弹窗

local OLegendElfTipsRightView = class("OLegendElfTipsRightView", cc.Layer)
local HeadCell =  class("HeadCell", cc.Layer)

local OL_ElfDreamController = require("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamController").getInstance()
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()


function OLegendElfTipsRightView:create(data)
    local view = OLegendElfTipsRightView.new()
    Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfTipsRightView_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function OLegendElfTipsRightView:initView(data)
    self.dreamConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendDreamConfig()
    self.moonModle = require('game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonModule'):create()
    self.mapModule = OL_MapController:getMapModule()
    self.ui.m_topLeftText:setString(getLang("52903936"))
    self.ui.m_topRightText:setString(getLang("52903937"))
    self.ui.m_topMidText:setString(getLang("52903942"))

    local strValue = getLang("52903943")
    local ts = cc.size(480,125)
    local tcolor = cc.c3b(188,188,188)
    local fs = 18
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    self.ui.m_lableNode:addChild(resLabel)
    self:initTabView()
    return true
end

function OLegendElfTipsRightView:initTabView()
    self:initEnemy()
    self:updateEnemy()
    self:updateBoss()
end

function OLegendElfTipsRightView:initEnemy()
    local leftMonsterData = {} 
    for k, v in pairs(self.dreamConfig.leftMonsterInfo) do 
        leftMonsterData[k] = {} 
        for kk, vv in pairs(v) do 
            leftMonsterData[k][kk] = vv 
        end 
    end
    local rightMonsterData = {} 
    for k, v in pairs(self.dreamConfig.rightMonsterInfo) do 
        rightMonsterData[k] = {} 
        for kk, vv in pairs(v) do 
            rightMonsterData[k][kk] = vv 
        end 
    end
    table.sort(leftMonsterData,function (a,b)
        return tonumber(a.monsterSort) > tonumber(b.monsterSort)
    end)
    table.sort(rightMonsterData,function (a,b)
        return tonumber(a.monsterSort) > tonumber(b.monsterSort)
    end)
    self.leftMonsterData = leftMonsterData
    self.rightMonsterData = rightMonsterData
    self.monsterName = self.dreamConfig.descArr
end

function OLegendElfTipsRightView:updateBoss()
    local sf_1,sf_2 = self:getShowBossImg()
    self.ui.m_leftPlayerImg:setSpriteFrame(CCLoadSprite:call("getSF", sf_1))
    self.ui.m_rightPlayerImg:setSpriteFrame(CCLoadSprite:call("getSF", sf_2))
end

function OLegendElfTipsRightView:updateEnemy()
    local leftInfo = OL_ElfDreamController.leftMonsterInfo or {}
    local rightInfo = OL_ElfDreamController.rightMonsterInfo or {}
    if not self.enemys then
        self.enemys = {}
    end
    self.ui.m_listNode:removeAllChildren()
    
    for index, data in pairs(self.leftMonsterData) do
        if index == 1 then
            -- boss单独显示
        else
            if not self.enemys[data.monsterId] then
                local enemyNode = HeadCell:create()
                local enemyData = {}
                enemyData.enemyNode = enemyNode
                enemyData.isFinish = false
                self.enemys[data.monsterId] = enemyData
                enemyNode:setPosition(-320 , - (index - 1) * 110)
                self.ui.m_listNode:addChild(enemyNode)
            end
            -- leftInfo[index] = leftInfo[index]
            -- rightInfo[index] = rightInfo[index]
            monsterData = {
                leftMonsterData = self.leftMonsterData[index],
                rightMonsterData = self.rightMonsterData[index],
                leftData = leftInfo[#self.leftMonsterData - index + 1],
                rightData = rightInfo[#self.leftMonsterData - index + 1],
                desc = self.monsterName[#self.leftMonsterData - index + 1]
            }
            self.enemys[data.monsterId].enemyNode:refreshCell(monsterData)
        end 
    end
end

function OLegendElfTipsRightView:getShowBossImg()
    local left,right = false,false
    local leftInfo = OL_ElfDreamController.leftMonsterInfo
    local rightInfo = OL_ElfDreamController.rightMonsterInfo
    local img_1,img_2 = "jinglingqu_wenhao.png","jinglingqu_wenhao.png"
    if not leftInfo or not rightInfo then
        return img_1,img_2
    end
    leftBoss = self.leftMonsterData[1]
    rightBoss = self.rightMonsterData[1]
    for key, value in pairs(leftInfo) do
        if key == #leftInfo then break end
        if tonumber(value.targetNum) > tonumber(value.killNum) and value.monsterId ~= leftBoss.monsterId then
            left = false
            break
        else
            left = true
        end
    end
    for key, value in pairs(rightInfo) do
        if key == #rightInfo then break end
        if tonumber(value.targetNum) > tonumber(value.killNum) and value.monsterId ~= leftBoss.monsterId then
            right = false
            break
        else
            right = true
        end
    end
    img_1 = left and "elfDream_monster_"..leftBoss.monsterId..".png" or "jinglingqu_jingling.png"
    img_2 = right and "elfDream_monster_"..rightBoss.monsterId..".png" or "jinglingqu_jingling.png"
  
    return img_1,img_2

end

function OLegendElfTipsRightView:onEnter()
      
end 

function OLegendElfTipsRightView:onExit()

end 

---------------------HeadCell-----------------------
function HeadCell:create(params)
    local view = HeadCell:new()
    utils.getExtendClass("Template_ui"):create(view, "OLegendIElfTipsCell.ccbi", 0, nil, true, nil)
    if view:initView(params) then
        return view
    end
    return nil
end

function HeadCell:initView(params)
    registerTouchHandler(self)
    return true
end

function HeadCell:refreshCell(monsterData)
    self.ui.m_titleText:setString(getLang(monsterData.desc))
    self:refreshLeftNode(monsterData.leftMonsterData,monsterData.leftData)
    self:refreshRightNode(monsterData.rightMonsterData,monsterData.rightData)
    -- body
end

function HeadCell:refreshLeftNode(data,info)
    self.leftData = data
    local ememyData = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(data.monsterId)
    local adSprSF = CCLoadSprite:call("getSF", ememyData.icon .. ".png")
    if adSprSF then
        self.ui.m_leftIcon:setSpriteFrame(adSprSF)
    end
    self.ui.m_leftCount:setString("x"..data.monsterNum)
    
    local isFinish = false
    if info then
        isFinish = tonumber(info.killNum) >= tonumber(info.targetNum)
    end
    self.ui.m_leftFinish:setVisible(isFinish)
end

function HeadCell:refreshRightNode(data,info)
    self.rightData = data
    local ememyData = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(data.monsterId)
    local adSprSF = CCLoadSprite:call("getSF", ememyData.icon .. ".png")
    if adSprSF then
        self.ui.m_rightIcon:setSpriteFrame(adSprSF)
    end
    self.ui.m_rightCount:setString("x"..data.monsterNum)
    local isFinish = false
    if info then
        isFinish = tonumber(info.killNum) >= tonumber(info.targetNum)
    end
    self.ui.m_rightFinish:setVisible(isFinish)
end

function HeadCell:onButtonLeft()
    OL_Controller:openMonsterDetailView(self.leftData.monsterId)
end

function HeadCell:onButtonRight()
    OL_Controller:openMonsterDetailView(self.rightData.monsterId)
end

function HeadCell:onTouchBegan(x, y)
    local a,b =self.ui.m_pSpriteBg_L:getPosition()

    if (isTouchInside(self.ui.m_pSpriteBg_L, x, y)) then
        self.m_tp = ccp(x, y)
        self.m_tt = GlobalData:call("getTimeStamp")
        self.isLeft = true
        return true
    end
    if (isTouchInside(self.ui.m_pSpriteBg_R, x, y)) then
        self.m_tp = ccp(x, y)
        self.m_tt = GlobalData:call("getTimeStamp")
        self.isLeft = false
        return true
    end
    return false
end

function HeadCell:onTouchEnded(x, y)
    if ccpDistance(self.m_tp, ccp(x, y)) > 10 then
        return
    end
    if self.m_tt - GlobalData:call("getTimeStamp") > 0 then
        return
    end
    if self.isLeft then
        OL_Controller:openMonsterDetailView(self.leftData.monsterId)
    else
        OL_Controller:openMonsterDetailView(self.rightData.monsterId)
    end
end

return OLegendElfTipsRightView