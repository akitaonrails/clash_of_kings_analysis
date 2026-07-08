--@Description: 驻守部队详情Cell
--@Author: HanXiaoQiang
--@Date: 2019-12-30 10:38:49
--@LastEditTime: 2019-12-30 10:39:09
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceMarchCell = class("CiviMiracleDefenceMarchCell",function()
    return CCTableViewCell:new()
end)

function CiviMiracleDefenceMarchCell:create()
    local cell = CiviMiracleDefenceMarchCell.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMarchCell_ui"):create(cell)
    return cell
end

function CiviMiracleDefenceMarchCell:refreshCell(info,idx)
    -- dump(info,"hxq CiviMiracleDefenceMarchCell info is ")    
    self.index = idx + 1
    self.m_info = info
    self.parent = info.parent    
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    self.arriveTime = 0
    --玩家部队
    if not info.isHeiqishi then
        self.ui.m_armyNode:setVisible(false)
        self.ui.m_playerNode:setVisible(true)
        self:setPlayerInfo()      
    --黑骑士部队
    else
        self.ui.m_playerNode:setVisible(false)
        self.ui.m_armyNode:setVisible(true)
        self:setArmyInfo()
    end
    --折叠状态
    if info.isOpen then       
        if not CCCommonUtilsForLua:isFunOpenByKey("civi_miracle_v2") or not info.isHeiqishi then
            self:addSoldierList() 
        end
        self.ui.m_marchNode:setVisible(true)
        self.ui.m_arrowSpr:setRotation(90)
        self.ui.m_armyBtn:setRotation(90)
    else
        self.ui.m_marchNode:setPositionY(0)
        self.ui.m_playerNode:setPositionY(0)
        self.ui.m_armyNode:setPositionY(0)        
        self.ui.m_arrowSpr:setRotation(0)
        self.ui.m_armyBtn:setRotation(0)
        self.ui.m_marchNode:setVisible(false)
    end

end

--@description:设置玩家信息 
--@param : nil
--@return: nil
function CiviMiracleDefenceMarchCell:setPlayerInfo()
    --头像
    self.ui.m_headNode:removeAllChildren()
    local pic = self.m_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local head = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", head, 65, true)   
    self.ui.m_headNode:addChild(head)
    local picVer = atoi(self.m_info.picVer)
    local uid = self.m_info.uid
    local m_headImgNode = HFHeadImgNode:call("create")
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        local node = self.ui.m_headNode
        m_headImgNode:call(
            "initHeadImgUrl2",
            node,
            CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
            1.0,
            68,
            true
        )
    end
    self.ui.m_name:setString(self.m_info.name)
    self.ui.m_num:setString(CC_CMDITOAL(self.m_info.totalTroops))
end

--@description:设置黑骑士信息 
--@param : nil
--@return: nil
function CiviMiracleDefenceMarchCell:setArmyInfo()
    self.startTime = tonumber(self.m_info.startTime) / 1000
    self.arriveTime = tonumber(self.m_info.arriveTime) / 1000
    if self.arriveTime - getTimeStamp() > 0 then
        self:registerUpdate()
    else
        self.ui.m_cdTimeTxt:setString(CC_SECTOA(0))
    end
    self.ui.m_roundTxt:setString(getLang("10300049",self.m_info.round,DataController.CiviMiracleDefenceController:getMaxRound()))
    self.ui.m_numsTxt:setString(getLang("10300051",CC_CMDITOAL(self.m_info.totalTroops)))
    self.ui.m_attackTxt:setString(getLang("10300052",CC_CMDITOAL(self.m_info.damage)))
end


--@description:展开玩家部队心详情 
--@param : nil
--@return: nil
function CiviMiracleDefenceMarchCell:onClickPlayerBtn()
    self.parent:onClickFlodTroopBtn(self.index)
end

--@description:展开黑骑士部队详情 
--@param : nil
--@return: nil
function CiviMiracleDefenceMarchCell:onClickArmyBtn()
    self.parent:onClickFlodTroopBtn(self.index)
end

--@description:展开黑骑士部队详情 - 新版改为独立界面
--@param : nil
--@return: nil
function CiviMiracleDefenceMarchCell:onClickArmyBtnNew()
    local view = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleArmyDetailView"):create(self.m_info)
    PopupViewController:addPopupView(view)
end

--@description: 创建士兵
--@param : nil
--@return: nil
function CiviMiracleDefenceMarchCell:addSoldierList()
    local cell = Drequire("game.CivFortress.YuanJunSoldierCell_lua")
    local i = 1
    local j = 1

    local function addNode(soldierNode)
        self.ui.m_infoList:addChild(soldierNode)
        soldierNode:setPosition(cc.p((i-1)*320, -100 * j))
        if i == 1 then
            i = 2
        else
            i = 1
            j = j + 1
        end
    end

    local info = self.m_info
    if info.petDragon then
        local view = cell:create(1, info.petDragon)
        addNode(view) 
    end

    if info.newGeneral then
        local view = cell:create(2, info.newGeneral)
        addNode(view)
    end

    for i, troop in pairs(info.soldiers) do
        local view = cell:create(3, troop, tonumber(info.raceType))
        addNode(view)
    end

    if i == 1 then
        j = j - 1
    end
    self.ui.m_soldireBG:setContentSize(cc.size(640,j*100))
    self.ui.m_marchNode:setPositionY(j*100)    
    self.ui.m_playerNode:setPositionY(j*100)  
    self.ui.m_armyNode:setPositionY(j*100)
end

function CiviMiracleDefenceMarchCell:onEnter()
    if self.arriveTime - getTimeStamp() > 0 then
        self:registerUpdate()
    end
end

function CiviMiracleDefenceMarchCell:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end


--@description:注册定时器 
--@param : nil
--@return: nil
function CiviMiracleDefenceMarchCell:registerUpdate()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))        
    self:updateTime(0)
end

function CiviMiracleDefenceMarchCell:updateTime( dt )    
    if self.arriveTime > getTimeStamp() then
        local scale = 1 - (self.arriveTime - getTimeStamp()) / (self.arriveTime - self.startTime)
        scale = math.min(scale,1)
        scale = math.max(scale,0)
        self.ui.m_cdTimeTxt:setString(CC_SECTOA(self.arriveTime - getTimeStamp()))
        self.ui.m_proSpr:setScaleX(scale)
    else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end

return CiviMiracleDefenceMarchCell