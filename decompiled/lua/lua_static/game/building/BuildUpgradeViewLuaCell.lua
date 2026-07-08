-- 建筑升级cell
local BuildUpgradeViewLuaCell = class("BuildUpgradeViewLuaCell", cc.TableViewCell)

local MSG_REFREASH_BUILD_UPGRADE = "msg_refreash_build_upgrade"
local MSG_SCIENCE_CLOSE = "_science_close"
local MSG_BUILD_CELL = "msg_build_cell"
local BUILD_QUEUE_1ST = 1101
local BUILD_QUEUE_2ND = 1102
local BUILD_QUEUE_3RD = 1103
local SCIENCE_QUEUE_1ST = 3701
local SCIENCE_QUEUE_2ND = 3702

function BuildUpgradeViewLuaCell:ctor(info)
    utils.getExtendClass( "Template_ui" ):create(self,"BuildUpgradeViewLuaCell.ccbi",0,nil,true,{'onClickGo'})
    self:initCell(info)
end

function BuildUpgradeViewLuaCell:initCell(info)
    self.m_isOk = false
    self.m_info = info
end

-- showType:1升级内容；2.升级要求标题；3.要求内容；
function BuildUpgradeViewLuaCell:refreshCell( idx, info )
    self.m_index = idx
    self.m_info = info
    local showType = info.showType
    self.showType = showType
    for index = 1, 3 do
        self.ui["m_node"..index]:setVisible(showType == index)
    end
    if showType == 1 then
        self.ui.m_paraName:setString(info.name)
        self.ui.m_paraNum:setString(info.num)
        self.ui.m_nextNum:setString(info.nextMsg)
    elseif showType == 2 then
        self.ui.m_titleLabel:setString(info.title)
    elseif showType == 3 then
        self:refreshConditionCell()
    end
end

function BuildUpgradeViewLuaCell:refreshConditionCell(info)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    if info then self.m_info = info end
    
    self.m_isOk = false
    local param = self.m_info.param
    self.m_type = param._type
    self.m_itemId = param.itemId
    self.m_value = param.value
    self.m_isShow = param.isShow or false
    self.m_initPrice = param.initPrice or 0
    self.m_cityType = param.cityType or CityType.CityMain
    self.m_isNewBuild = param.isNewBuild or false
    self.m_buildId = param.m_buildId or 0
    self.m_parentType = param.parentType or 0
    
    self.m_gotoBuildId = 0
    self.tmpNum = 0
    self.m_hintText = ""

    local tmpCellName = ""
    local tmpCellValue = 0
    local tmpSumValue = 0
    local starPro = 0
    self.ui.m_value2Label:setString("")
    self.ui.m_nodeCompare:setVisible(false)
    self.ui.m_nodeParticle:setVisible(false)
    setLabelReduce(self.ui.m_valueLabel, 0,"",true)
    
    local picName = ""
    if self.m_type == 0 then--资源
        picName = CCCommonUtilsForLua:call("getResourceIconByType",self.m_itemId)
        tmpCellName = CCCommonUtilsForLua:call("getResourceNameByType",self.m_itemId)
        tmpCellValue = self.m_value
        self.m_isOk = CCCommonUtilsForLua:call("isEnoughResourceByType",self.m_itemId, self.m_value)
        tmpSumValue = CCCommonUtilsForLua:call("getCurResourceByType",self.m_itemId)

        if self.m_itemId == -1 then
            tmpSumValue = 0
            tmpCellValue = self.m_value
            picName = "item513.png"
            tmpCellName = "VIP"
            
            local vipValue = tmpCellValue
            if tmpCellValue>10 then
                picName = "item516.png"
                tmpCellName = "SVIP"
                vipValue = tmpCellValue-10
            end
            tmpCellName = tmpCellName..CC_ITOA(vipValue)
            self.ui.m_valueLabel:setString("")
            self.ui.m_nameLabel:setString(tmpCellName)

            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local vipPoints = playerInfo:getProperty("vipPoints")
            local vipLevel = VipUtil:call("getVipLevel", vipPoints)
            local SVIPLevel = playerInfo:getProperty("SVIPLevel")
            tmpSumValue = vipLevel + SVIPLevel
            self.m_isOk = tmpSumValue>=tmpCellValue
        end
    elseif self.m_type == 1 then--道具
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_itemId))
        tmpCellName = toolInfo:call("getName")
        tmpCellValue = self.m_value
        picName = toolInfo:getProperty("icon")..".png"
        tmpSumValue = toolInfo:call("getCNT")
        if tmpSumValue >= tmpCellValue then
            self.m_isOk = true
        end
    elseif self.m_type == 2 then--建筑
        local buildId = self.m_itemId
        if self.m_cityType == CityType.CityMain and buildId > 9999999 then--配置了荣耀阶段 例如 42903140 中 id：429000， 等级 30， 荣耀 1，阶段 40%
            starPro = buildId%100
            buildId = buildId/100
            m_itemId = buildId
        end
        local lv = buildId%1000
        tmpCellValue = lv
        buildId = buildId-lv
        local MaxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
        if lv > MaxBuildLv or starPro>0 then
            lv = lv - MaxBuildLv
            if FunBuildController:call("isExistBuildByTypeStarnum", buildId, lv, starPro) then
                self.m_isOk = true
            end
        else
            if (FunBuildController:call("isExistBuildByTypeLv", buildId, lv)) then
                self.m_isOk = true
            end
        end
        local buildDict = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(buildId))
        local name = buildDict:valueForKey("name"):getCString()
        tmpCellName = getLang(name)
        picName = buildDict:valueForKey("pic"):getCString()
        if(GlobalData:call("shared"):getProperty("contryResType")==0) then
            picName = picName..".png"
        else
            picName = picName.."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png"
        end
        if self.m_isShow then
            picName = "build_icon.png"
        end
        if not self.m_isOk then
            self.m_gotoBuildId = FunBuildController:call("getMaxLvBuildByType", buildId)
        end
    elseif self.m_type == 3 then--没有空闲队列
        picName = "icon_time.png";
        local qinfo = QueueController:call("getQueueInfoByQid", self.m_value)
        local key = qinfo:getProperty("key")
        local qType = qinfo:getProperty("type")
        self.tmpTime = qinfo:getProperty("finishTime") - LuaController:call("getWorldTime");

        if qType == QueueType.TYPE_BUILDING or qType == QueueType.TYPE_CIV_FORTRESS then
            local bInfo = FunBuildController:call("getFunbuildForLua", atoi(key))
            local buildState = bInfo:getProperty("state")
            if buildState == FUN_BUILD_UPING then
                tmpCellName = getLang("102273", getLang(bInfo:getProperty("name")))
            elseif buildState == FUN_BUILD_CREATE then
                tmpCellName = getLang("102274", getLang(bInfo:getProperty("name")))
            end
        elseif qType == QueueType.TYPE_SCIENCE then
            local scId = QueueController:call("getInstance"):call("callgetItemId",key)
            local scName = CCCommonUtilsForLua:call("getNameById", tostring(scId))
            tmpCellName = getLang("102273", scName)
        end
        tmpCellValue = self.m_value
        self.m_isOk = false
    elseif self.m_type == 4 then
        if self.m_itemId == RewardType.R_POWER then
            picName = "icon_combat.png"
        elseif self.m_itemId == RewardType.R_EXP then
            picName = "icon_exp.png"
        end
        tmpCellName = ""
        tmpCellValue = self.m_value
        self.m_isOk = false
    elseif self.m_type == 5 then
        picName = "book.png"
        tmpCellValue = self.m_value
        
        local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
        tmpCellName = getLang("121989", name, CC_ITOA(self.m_value))
        self.m_isOk = true
        if GlobalData:call("shared"):getProperty("scienceInfo"):call("isScienceMapCanFind",self.m_itemId,self.m_value) then
            self.m_isOk = false
        end
    elseif self.m_type == 9 then--声望等级
        local reqReputationLevel = self.m_value
        local reqReputationType = self.m_itemId

        local reqReputationName = CivilizationController:getCivPrestigeNameByLevel(reqReputationLevel)
        local curReputationLevel = CivilizationController:getCivPresigeLevelByType(reqReputationType)
        local reqReputationTypeName = CivilizationController:getCivilizationNameByType(reqReputationType)
        local icon = CivilizationController:getIconNameByLevel(reqReputationLevel)
        if string.isNilOrEmpty(reqReputationName) then
            reqReputationName = _lang("5530086")--5530086=任意文明
        end
        tmpCellName = reqReputationTypeName.." "..reqReputationName
        picName = icon..".png"
        self.m_isOk = true
        if curReputationLevel < reqReputationLevel then
            self.m_isOk = false
        end
    elseif self.m_type == 10 then--先祖之魂晋升
        local promotionId = self.m_itemId
        local missionId = self.m_value
        local missioinCurNum = self.m_initPrice
        local missioinReqNum = 0
        local desText = ""
        local conditions = CCCommonUtilsForLua:call("getPropByIdGroup","scienceRacePromotion",promotionId,"unlocking_condition")
        if not string.isNilOrEmpty(conditions) then
            local missions = string.splitNSep(str,"|;")
            for _,v in ipairs(missions) do
				if v and v[1] == missionId then
					missioinReqNum = atoi(v[2])
                    desText = v[3]
                    break
				end
			end
        end
        tmpCellName = desText
        tmpCellValue = missioinReqNum
        tmpSumValue = missioinCurNum
        self.m_isOk = missioinCurNum >= missioinReqNum
        if CCCommonUtilsForLua:isFunOpenByKey("science_race_opti1") then
            self.ui.m_nodeSwitch:setVisible(true)
        end
    elseif self.m_type == 13 then--先祖之魂晋升切换条件
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_itemId))
        tmpCellName = toolInfo:call("getName")
        tmpCellValue = self.m_value
        picName = toolInfo:getProperty("icon")..".png"
        tmpSumValue = toolInfo:call("getCNT")
        if tmpSumValue >= tmpCellValue then
            self.m_isOk = true
        end
        self.ui.m_nodeSwitch:setVisible(true)
    end
    
    self.ui.m_picNode:removeAllChildren()
    local pic = nil
    if self.m_type == 1 or self.m_type == 13 then
        pic = CCLoadSprite:createSprite(picName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    elseif self.m_type ~= 10 and self.m_type ~= 11 and m_type ~= 12 then
        pic = CCLoadSprite:createSprite(picName)
    end
    if pic then
        if self.m_type == 2 or self.m_type == 6 then
            if self.m_isShow then
                CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 60, true);
            else 
                CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true);
            end
        elseif self.m_type == 5 then
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 60, true);
        else
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true);
        end
        self.ui.m_picNode:addChild(pic)
    end
    
    self.ui.m_nameLabel:setColor(cc.c3b(255, 255, 255))
    self.ui.m_valueLabel:setColor(cc.c3b(255, 255, 255))
    
    self.ui.m_nameLabel:setString(tmpCellName)
    if (self.m_type == 2) then
        local tmpBuildName = tmpCellName.." "..getLang("102272", CC_CMDITOA(tmpCellValue))
        local MaxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
        if tmpCellValue > MaxBuildLv then
            tmpCellValue = tmpCellValue - MaxBuildLv
            if starPro>0 then
                tmpBuildName = tmpCellName .. " " .._lang_1("101699",CC_ITOA(tmpCellValue+1))
                tmpBuildName = tmpBuildName .. " " .. _lang("160022")..CC_ITOA(starPro) .. "%"
            else
                tmpBuildName = tmpCellName .. " " .._lang("160001") .." " .. CC_CMDITOA(tmpCellValue)
            end
        end
        self.ui.m_valueLabel:setString("")
        self.ui.m_nameLabel:setString(tmpBuildName)
    elseif (self.m_type == 6) then
        local tmpBuildName = tmpCellName.." "..getLang("102272", CC_CMDITOA(tmpCellValue))
        self.ui.m_valueLabel:setString("");
        self.ui.m_nameLabel:setString(tmpBuildName)
    elseif (self.m_type == 3) then
        self.m_tmpName = tmpCellName
        self.ui.m_nameLabel:setString(self.m_tmpName.." "..CC_SECTOA(self.tmpTime))
        self.ui.m_valueLabel:setString("")
    elseif (self.m_type == 7) then
        self.m_tmpName = tmpCellName
        self.ui.m_nameLabel:setString(self.m_tmpName.." "..CC_SECTOA(self.tmpTime))
        self.ui.m_valueLabel:setString("")
    elseif (self.m_type == 0) then
        local curCellValue = tmpCellValue
        if (self.m_initPrice > 0) then
            -- 幸运日特殊处理
            curCellValue = self.m_initPrice
        end
        if m_itemId~=-1 then
            if(self.m_isShow) then
                self.ui.m_nameLabel:setString(CC_CMDITOA(tmpSumValue))
                if CCCommonUtilsForLua:call("isFlip") then
                    self.ui.m_valueLabel:setString(string.format("/%s",CC_CMDITOA(curCellValue)))
                    self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX()-self.ui.m_nameLabel:getContentSize().width*self.ui.m_nameLabel:getScaleX())
                else
                    self.ui.m_valueLabel:setString(string.format("/%s",CC_ITOA_K(curCellValue)))
                    self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX()+self.ui.m_nameLabel:getContentSize().width*self.ui.m_nameLabel:getScaleX())
                end
                if (not m_isOk) then
                    self.ui.m_nameLabel:setColor(cc.c3b(255,0,0))
                end
            else 
                self.ui.m_nameLabel:setString("");
                self.ui.m_valueLabel:setString(string.format("%s",CC_CMDITOA(curCellValue)));
                if (not self.m_isOk) then
                    self.ui.m_valueLabel:setColor(cc.c3b(255,0,0))
                end
                self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX())
            end
            if (self.m_initPrice > 0) then
                setLabelReduce(self.ui.m_valueLabel, 2, CC_ITOA_K(tmpCellValue), self.m_isOk)
                if (self.m_isOk) then
                    local tmp = tonumber(tmpCellValue) / tonumber(curCellValue) * 100
                    tmp = math.floor(tmp + 0.1)
                    local resReduce = 100- tmp
                    local str = "-"
                    str = str..CC_ITOA(resReduce)
                    str = str.."%"
                    self.ui.m_reduceTxt:setString(str)
                end
            end
        else
            if m_isShow and m_isOk==false then
                self.ui.m_nameLabel:setColor(cc.c3b(255,0,0))
            end
        end
    elseif (self.m_type == 4) then
        self.ui.m_valueLabel:setString("")
        self.ui.m_nameLabel:setString(string.format("+%s",CC_CMDITOA(tmpCellValue)))
    elseif (self.m_type == 5) then
        self.ui.m_valueLabel:setString("")
    elseif(self.m_type == 8) then
        local tmpBuildName = tmpCellName.." "..getLang("160001").." "..CC_CMDITOA(tmpCellValue)
        self.ui.m_valueLabel:setString("")
        self.ui.m_nameLabel:setString(tmpBuildName)
    elseif(self.m_type == 9) then
        if not self.m_isOk then
            self.ui.m_nameLabel:setColor(cc.c3b(255,0,0))
        end
        self.m_valueLabel:setString("")
    elseif(self.m_type == 10) then
        self.ui.m_nameLabel:setString(_lang_1(tmpCellName, CC_ITOA(tmpCellValue)))
        self.ui.m_valueLabel:setString(CC_CMDITOA(tmpSumValue))
        self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX()+self.ui.m_nameLabel:getContentSize().width*self.ui.m_nameLabel:getScaleX()+15)
        self.ui.m_value2Label:setString(string.format("/%s",CC_CMDITOA(tmpCellValue)))
        self.ui.m_value2Label:setPositionX(self.ui.m_valueLabel:getPositionX()+self.ui.m_valueLabel:getContentSize().width*self.ui.m_valueLabel:getScaleX())
        if not self.m_isOk then
            self.ui.m_nameLabel:setColor(cc.c3b(255,0,0))
        end
    else 
        self.ui.m_valueLabel:setString(CC_ITOA_K(tmpCellValue))
        if (self.m_type==1 or self.m_type==13) then
            self.ui.m_valueLabel:setString(CC_ITOA_K(tmpSumValue))
            self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX()+self.ui.m_nameLabel:getContentSize().width*self.ui.m_nameLabel:getScaleX()+15)
            if CCCommonUtilsForLua:call("isFlip") then
                self.ui.m_value2Label:setString(string.format("/%s",CC_CMDITOA(tmpCellValue)))
                self.ui.m_value2Label:setAnchorPoint(cc.p(1,0.5))
                self.ui.m_value2Label:setPositionX(self.ui.m_valueLabel:getPositionX()-self.ui.m_valueLabel:getContentSize().width*self.ui.m_valueLabel:getScaleX())
            else
                self.ui.m_value2Label:setString(string.format("/%s",CC_ITOA_K(tmpCellValue)))
                self.ui.m_value2Label:setPositionX(self.ui.m_valueLabel:getPositionX()+self.ui.m_valueLabel:getContentSize().width*self.ui.m_valueLabel:getScaleX())
            end
        end
    end
    
    self.ui.m_btn:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, "")
    local posX = 0
    if self.ui.m_value2Label:getString() == "" then
        posX = self.ui.m_valueLabel:getPositionX() + self.ui.m_valueLabel:getContentSize().width*self.ui.m_valueLabel:getScaleX()
    else
        posX = self.ui.m_value2Label:getPositionX() + self.ui.m_value2Label:getContentSize().width*self.ui.m_value2Label:getScaleX()
    end

    if (self.m_isOk) then
        if (self.ui.m_yesSprite:getPositionX() - 30 < posX) then
            self.ui.m_yesSprite:setPositionX(posX + 30)
        end
        self.ui.m_yesSprite:setVisible(true)
        self.ui.m_noSprite:setVisible(false)
    else 
        if (self.ui.m_noSprite:getPositionX() - 30 < posX) then
            self.ui.m_noSprite:setPositionX(posX + 30)
        end
        self.ui.m_yesSprite:setVisible(false)
        self.ui.m_noSprite:setVisible(true)

        if self.m_type == 0 or self.m_type == 1 or self.m_type == 13 then
            self.ui.m_btn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("102153"))
            -- 大本6级以前，获取更多有“火焰框”圈住
            local castleLevel = FunBuildController:call("getMainCityLv")
            if self.ui.m_nodeParticle and castleLevel < 6 then
                self:addFireParticle()
            end
        elseif self.m_type == 2 then
            if self.m_gotoBuildId > 0 then
                self.ui.m_btn:setVisible(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("103658"))--103658=跳转
                self.m_hintText = getLang("10010020", tmpCellName, CC_CMDITOA(tmpCellValue))--10010020=需要{0}达到{1}级才能升级！
                if self.m_isShow or self.m_cityType ~= CityType.CityMain then
                    self.ui.m_btn:setVisible(false)
                end
            elseif CCCommonUtilsForLua:isFunOpenByKey("unbuilt_jump") then
                --未找到关联建筑
                self.ui.m_btn:setVisible(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("106228"))--106228=前往
                if self.m_isNewBuild then
                    self.m_hintText = getLang("10010019", tmpCellName, CC_CMDITOA(tmpCellValue))--10010019=需要{0}达到{1}级才能建造！
                else
                    self.m_hintText = getLang("10010020", tmpCellName, CC_CMDITOA(tmpCellValue))--10010020=需要{0}达到{1}级才能升级！
                end
                if self.m_isShow or self.m_cityType ~= CityType.CityMain then
                    self.ui.m_btn:setVisible(false)
                end
            end
        elseif (self.m_type == 3) then
            self.ui.m_btn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("104903"))
        elseif(self.m_type == 5) then
            self.ui.m_btn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("103658"))
        elseif ((self.m_type == 6 or self.m_type == 8) and self.m_gotoBuildId > 0) then
            self.ui.m_btn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("103658"))
            if (self.m_isShow) then
                self.ui.m_btn:setVisible(false)
            end
        elseif (self.m_type == 7) then
            self.ui.m_btn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("104903"))
        end
        if(self.m_type == 1 or self.m_type == 2 or self.m_type == 3 or self.m_type == 5 or self.m_type == 6 or self.m_type == 7 or self.m_type == 10 or self.m_type == 13) then
            self.ui.m_nameLabel:setColor(cc.c3b(255,0,0))
            self.ui.m_valueLabel:setColor(cc.c3b(255,0,0))
        end
    end

    if self.m_type == 4 then
        self.ui.m_yesSprite:setVisible(false);
        self.ui.m_noSprite:setVisible(false);
    end
    if self.m_type == 11 then --开拓之路
        local dict = CCDictionary:create()
        require("game.ExploreRoad.ExploreRoadController").getInstance():getExploreRoadLimit(dict)
        local tbl = dictToLuaTable(dict)
        if tbl.noData then
            self.m_isOk = true
            return
        end
        self.ui.m_valueLabel:setString("")
        local isUnlock= tbl.isUnlock
        self.ui.m_nameMarquee:setVisible(true)
        self.ui.m_nameMarquee:setString(tbl.desc)
        if isUnlock then
            self.ui.m_reduceTxt:setString("")
            self.ui.m_nameMarquee:setColor(cc.c3b(255,255,255))
            self.ui.m_reduceTxt:setColor(cc.c3b(255,255,255))
            self.tmpTime = -1
            self.m_isOk = true
        else
            local serverOpenTimeForUser = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
            self.tmpTime = serverOpenTimeForUser + atoi(tbl.time)
            self.ui.m_reduceTxt:setString(CC_SECTOA(self.tmpTime - GlobalData:call("shared"):getTimeStamp()))
            self.ui.m_nameMarquee:setColor(cc.c3b(255,0,0))
            self.ui.m_reduceTxt:setColor(cc.c3b(255,0,0))
            self.m_isOk = false
        end
        self.ui.m_yesSprite:setVisible(self.m_isOk)
        self.ui.m_noSprite:setVisible(not self.m_isOk)
    end
    
    if self.m_type == 12 then --纪元
        local dict = CCDictionary:create()
        require("game.Epoch.EpochController").getInstance():getEpochLimit(dict)
        local tbl = dictToLuaTable(dict)
        if tbl.noData then
            self.m_isOk = true
            return
        end
        self.ui.m_valueLabel:setString("")
        local isUnlock= tbl.isUnlock
        self.ui.m_nameMarquee:setVisible(true)
        self.ui.m_nameMarquee:setString(tbl.desc)
        if isUnlock then
            self.ui.m_reduceTxt:setString("")
            self.ui.m_nameMarquee:setColor(cc.c3b(255,255,255))
            self.tmpTime = -1
            self.m_isOk = true
        else
            self.tmpTime = -1
            self.ui.m_reduceTxt:setString("")
            self.ui.m_nameMarquee:setColor(cc.c3b(255,0,0))
            self.m_isOk = false
        end
        self.ui.m_yesSprite:setVisible(self.m_isOk)
        self.ui.m_noSprite:setVisible(not self.m_isOk)
    end
    self:setNameLabelDim()
end

function BuildUpgradeViewLuaCell:showHandAnim()
    if not self.m_hand then
        local hand = CCLoadSprite:createSprite("UI_hand.png")
        hand:setAnchorPoint(ccp(0, 0))
        hand:setPosition(ccp(self.m_btn:getPositionX(), self.m_btn:getPositionY() - 10))
        hand:setScale(0.8)
        hand:setRotation(90)
        self.ui.m_btn:getParent():addChild(hand)
        local move1 = cc.MoveBy:create(0.5, cc.p(0, 30))
        local move2 = cc.MoveBy:create(0.5, cc.p(0, -30))
        local seq = cc.Sequence:create(move1, move2)
        hand:runAction(cc.RepeatForever:create(seq))
        self.m_hand = hand
    end
    return m_hintText
end

function BuildUpgradeViewLuaCell:addFireParticle()
    local rect = self.ui.m_btn:getContentSize()
    local tmpStart = "ShowFire_"
    local maxP = rect.width/3
    local zero = cc.p(0,0)
    for i = 1, 5 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(rect.width/2, 0))
        particle:setPosition(cc.p(0, rect.height/2))
        self.ui.m_nodeParticle:addChild(particle)
        
        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(rect.width/2, 0))
        particle1:setPosition(cc.p(0, -rect.height/2-7.5))
        self.ui.m_nodeParticle:addChild(particle1)
    end
    
    tmpStart = "ShowFireUp_"
    maxP = rect.height/3
    for i = 1, 5 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(0, rect.height/2))
        particle:setPosition(cc.p(-rect.width/2, 0))
        self.ui.m_nodeParticle:addChild(particle)
        
        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(0, rect.height/2))
        particle1:setPosition(cc.p(rect.width/2, 0))
        self.ui.m_nodeParticle:addChild(particle1)
    end
    self.ui.m_nodeParticle:setVisible(true)
end

function BuildUpgradeViewLuaCell:isCellOk( )
    if not self.m_isOk then
        self.m_isOk = false
    end
    return self.m_isOk
end

function BuildUpgradeViewLuaCell:setNameLabelDim()
    local curWidth = self.ui.m_nameLabel:getContentSize().width*self.ui.m_nameLabel:getScaleX()
    local posX1 = self.ui.m_nameLabel:getPositionX()
    local posX2 = self.ui.m_noSprite:getPositionX()-25
    if self.m_type == 1 then
        posX2 = self.ui.m_valueLabel:getPositionX()-10
    end
    if curWidth > (posX2 - posX1) then
        if self.m_bIsPad then
            self.ui.m_nameLabel:setSystemFontSize(40)
        else
            self.ui.m_nameLabel:setSystemFontSize(16)
        end
        self.ui.m_nameLabel:setDimensions(posX2 - posX1 - 6, 0)
    end
end

function BuildUpgradeViewLuaCell:rectCallBack(obj)
    if self.showType ~= 3 then
        return
    end
    if self.m_type==3 or self.m_type == 7 then
        self.ui.m_rectPic:setVisible(true)
		local fadeout = cc.FadeOut:create(0.4)
		local fadein = cc.FadeIn:create(0.4)
        local seq = cc.Sequence:create(fadein, fadeout)
        self.ui.m_rectPic:runAction(cc.Repeat:create(seq,2))
    end
end

function BuildUpgradeViewLuaCell:spdCallBack()
    local gold_cnt = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
    local function spdCallBackByQType(_qType, _num)
        local qid = QueueController:call("getMinTimeQidByType", _qType)
        local qInfo = QueueController:call("getQueueInfoByQid", qid)
        local tmpTime = qInfo:getProperty("finishTime") - LuaController:call("getWorldTime")
        local key = qInfo:getProperty("key")
        local gold = CCCommonUtilsForLua:call('getGoldByTime', tmpTime)
        if gold <= gold_cnt then
            local num = _num ~= nil and _num or gold
            QueueController:call("startCCDQueue", qid, "", false, num, "", 1)
        else
            YesNoDialog:call("gotoPayTips")
        end
    end

    if self.m_parentType == 0 then
        local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING)
        local qInfo = QueueController:call("getQueueInfoByQid", qid)
        local tmpTime = qInfo:getProperty("finishTime") - LuaController:call("getWorldTime")
        local key = qInfo:getProperty("key")
        local gold = CCCommonUtilsForLua:call('getGoldByTime', tmpTime)
        if tmpTime <= GlobalData:call("shared"):getProperty("freeSpdT") then
            gold = 0
        end
        if FunBuildController:call("costCD", atoi(key), "", gold) then
        end
    elseif self.m_parentType == 1 then
        spdCallBackByQType(QueueType.TYPE_SCIENCE)
    elseif self.m_parentType == 2 then
        spdCallBackByQType(QueueType.TYPE_RACETECH)
    elseif self.m_parentType == 3 then
        spdCallBackByQType(QueueType.TYPE_CIV_FORTRESS, 1)
    end
end

function BuildUpgradeViewLuaCell:onEnterFrame(dt)
    if self.showType ~= 3 then
        return
    end
    if (self.m_type == 0) then
        if self.m_itemId == -1 then
            return
        end
        local t_isOk = CCCommonUtilsForLua:call("isEnoughResourceByType",self.m_itemId, self.m_value)
        local tmpSumValue = CCCommonUtilsForLua:call("getCurResourceByType",self.m_itemId)
        if self.m_isShow then
            self.ui.m_nameLabel:setString(CC_ITOA_K(tmpCellValue))
            if not t_isOk then
                self.ui.m_nameLabel:setColor(cc.c3b(255,0,0))
            else
                self.ui.m_nameLabel:setColor(cc.c3b(255,255,255))
            end
            if CCCommonUtilsForLua:call("isFlip") then
                self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX()-self.ui.m_nameLabel:getContentSize().width*self.ui.m_nameLabel:getScaleX())
            else
                self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX()+self.ui.m_nameLabel:getContentSize().width*self.ui.m_nameLabel:getScaleX())
            end
        else
            self.ui.m_nameLabel:setString("")
            if not t_isOk then
                self.ui.m_valueLabel:setColor(cc.c3b(255,0,0))
            else
                self.ui.m_valueLabel:setColor(cc.c3b(255,255,255))
            end
            self.ui.m_valueLabel:setPositionX(self.ui.m_nameLabel:getPositionX())
        end
        if self.m_isOk ~= t_isOk then
            CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_BUILD_UPGRADE)
        end
        self.m_isOk = t_isOk
    elseif self.m_type == 3 or self.m_type == 7 then
        self.tmpTime = self.tmpTime - 1
        self.ui.m_nameLabel:setString(self.m_tmpName.." "..CC_SECTOA(self.tmpTime))
        if self.tmpTime <= 0 then
            self:removeFromParent()
        end
    elseif self.m_type == 11 then
        local now = GlobalData:call("getTimeStamp")
        local leftTime = self.tmpTime - now
        if leftTime > 0 then
            self.ui.m_reduceTxt:setString(CC_SECTOA(leftTime))
        else
            CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_BUILD_UPGRADE)
        end
    end
end

function BuildUpgradeViewLuaCell:onClickGo()
    local state = (self.m_type==0 or self.m_type==1 or self.m_type==2 or self.m_type==3 or self.m_type == 6 or self.m_type == 7 or self.m_type == 5 or self.m_type==13)
    if not state then return false end
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)

    local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
    local curTime = GlobalData:call("shared"):call("getWorldTime")
    if self.m_type == 1 or self.m_type == 13 then
        if self.m_itemId == 210090 then--科技石
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.m_itemId))
            CCSafeNotificationCenter:call("postNotification", MSG_SCIENCE_CLOSE)
        elseif ( self.m_itemId == 212189 or self.m_itemId == 212069 or self.m_itemId == 36001829 or self.m_itemId == 36007996 or (self.m_itemId == 200065 and CCCommonUtilsForLua:isFunOpenByKey("sale_badge")) ) then
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.m_itemId))
            CCSafeNotificationCenter:call("postNotification", MSG_SCIENCE_CLOSE)
        else
            if self.m_parentType == 1 or self.m_parentType == 2 then
                CCSafeNotificationCenter:call("postNotification", MSG_SCIENCE_CLOSE)
            end
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("BatchBuyItemView"), "name")
            dict:setObject(CCString:create(self.m_itemId), "itemId")
            dict:setObject(CCString:create(self.m_value), "value")
            LuaController:call("openPopViewInLua", dict)
        end
    elseif self.m_type == 2 then
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        local scene = ImperialScene:call("getInstance")
        if self.m_gotoBuildId > 0 then
            local gotoBuildType = math.floor(self.m_gotoBuildId/1000)
            if scene then
                --当建筑未升级时，新引导直接跳转到建筑并且打开升级界面
                local isOpenUpgrade = false
                if CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") then
                    isOpenUpgrade = true
                    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING)
                    if QID_MAX ~= qid then
                        local qInfo = QueueController:call("getQueueInfoByQid", BUILD_QUEUE_1ST)
                        local _endTime = qInfo and qInfo:getProperty("endTime")
                        local _finishTime = qInfo:getProperty("finishTime")
                        local _itemId = qInfo:getProperty("itemId")
                        if((_endTime ~=0 and _endTime > curTime) or (_finishTime ~=0 and _finishTime > curTime)) then
                            isOpenUpgrade = _itemId ~= gotoBuildType
                        end
                        if isOpenUpgrade then
                            local qInfo = QueueController:call("getQueueInfoByQid", BUILD_QUEUE_2ND)
                            _endTime = qInfo and qInfo:getProperty("endTime")
                            _finishTime = qInfo:getProperty("finishTime")
                            _itemId = qInfo:getProperty("itemId")
                            if((_endTime ~=0 and _endTime > curTime) or (_finishTime ~=0 and _finishTime > curTime)) then
                                isOpenUpgrade = _itemId ~= gotoBuildType
                            end
                        end
                    end
                end
                if isOpenUpgrade then
                    scene:call("onMoveToBuildAndOpenUpgrade", self.m_gotoBuildId)
                else
                    scene:call("onMoveToBuildAndPlay", self.m_gotoBuildId, true)
                end
                PopupViewController:call("removeAllPopupView")
            else
                local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_gotoBuildId))
                local sceneType = buildInfo:getProperty("m_scene")
                if sceneType == 1 then
                    CCCommonUtilsForLua.jumpToTarget(1, CC_ITOA(gotoBuildType))
                elseif sceneType == 2 then
                    CCCommonUtilsForLua.jumpToTarget(13, CC_ITOA(self.m_gotoBuildId))
                end
            end
        elseif CCCommonUtilsForLua:isFunOpenByKey("unbuilt_jump") then
            --关联建筑未建造，查找符合的位置跳过去
            if scene then
                local buildId = self.m_itemId
                local lv = buildId % 100
                scene:call("onMoveToPosAndOpenCreate", buildId - lv, true)
                PopupViewController:call("removeAllPopupView")
            end
        end
    elseif self.m_type == 6 and self.m_gotoBuildId>0 then
    elseif self.m_type == 3 then
        if (self.m_parentType==0) then
            local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING)
            --打开新加速界面
            if CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") and CCCommonUtilsForLua:isFunOpenByKey("speedup_UI")  then
                local qInfo = allQueuesInfo[qid]
                require("game.speedup.UseSpeedUpController").getInstance():openUI(ItemSpdMenu.ItemSpdMenu_City, qInfo:getProperty("key"), qid)
            else
                local tmpTime = QueueController:call("getQueueInfoByQid", qid):getProperty("finishTime") - curTime
                local function spdCallBack()
                    self:spdCallBack()
                end
                YesNoDialog:showTime( getLang("102120") , spdCallBack, tmpTime, getLang("104903"));
            end
        elseif (self.m_parentType==1) then
            if CCCommonUtilsForLua:isFunOpenByKey("technology_weekly_card_tips") then --科技二队列优化
                local qInfo = QueueController:call("getQueueInfoByQid", SCIENCE_QUEUE_1ST)
                local key = qInfo:getProperty("key")
                local scId = QueueController:call("getInstance"):call("callgetItemId",key)
                local scienceInfo = GlobalData:call("shared"):getProperty("scienceInfo")
                local infoMap = scienceInfo:getProperty("infoMap")
                for k, v in pairs(infoMap) do
                    if v:getProperty("scienceId") == scId and qInfo:getProperty("finishTime") > curTime then
                        PopupViewController:call("removeLastPopupView")
                        if scId > 0 then
                            local dict = CCDictionary:create()
                            dict:setObject(CCString:create("SciencePopupView"), "name")
                            dict:setObject(CCString:create(scId), "scienceId")
                            LuaController:call("openPopViewInLua", dict)
                        end
                        break
                    end
                end
                if GlobalData:call("shared"):getProperty("scienceInfo"):call("isScienceMapCanFind",self.m_itemId,self.m_value) then
                    self.m_isOk = false
                end
            else
                local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_SCIENCE)
                local tmpTime = QueueController:call("getQueueInfoByQid", qid ):getProperty("finishTime") - LuaController:call("getWorldTime")
                local function spdCallBack()
                    self:spdCallBack()
                end
                YesNoDialog:showTime( getLang("121986") , spdCallBack, tmpTime, getLang("104903"),false);
            end
        elseif (self.m_parentType==2) then
            local qid = QueueController:call("getQueueInfoByQid", QueueType.TYPE_RACETECH)
            local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
            local qInfo = allQueuesInfos[m_qid]
            local tmpTime = qInfo:getProperty("finishTime") - LuaController:call("getWorldTime")
            local function spdCallBack()
                self:spdCallBack()
            end
            YesNoDialog:showTime( getLang("121986") , spdCallBack, tmpTime, getLang("104903"),false)
        elseif (self.m_parentType==3) then
            local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
            local qInfo = allQueuesInfos[self.m_value]
            local tmpTime = qInfo:getProperty("finishTime") - LuaController:call("getWorldTime")
            local function spdCallBack()
                self:spdCallBack()
            end
            YesNoDialog:showTime( getLang("102120") , spdCallBack, tmpTime, getLang("104903"),false)
        end
    elseif (self.m_type == 7) then
        local qType = QueueController:call("getQueueInfoByQid", self.m_value):getProperty("type")
        if (qType == QueueType.TYPE_DRAGON_BUILD) then
            local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_DRAGON_BUILD);
            local tmpTime = QueueController:call("getQueueInfoByQid", qid):getProperty("finishTime") - LuaController:call("getWorldTime")
            YesNoDialog:showTime( getLang("102120") , nil, tmpTime, getLang("104903"))
        end
    elseif (self.m_type == 5) then
        local scienceInfo = GlobalData:call("shared"):getProperty("scienceInfo")
        local infoRaceMap = scienceInfo:getProperty("infoRaceMap")
        for k, v in pairs(infoRaceMap) do
            if v:getProperty("scienceId") == self.m_itemId then
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("ScienceRacePopupView"), "name")
                dict:setObject(CCString:create(self.m_itemId), "scienceId")
                LuaController:call("openPopViewInLua", dict)
                break
            end
        end
        local infoMap = scienceInfo:getProperty("infoMap")
        for k, v in pairs(infoMap) do
            if v:getProperty("scienceId") == self.m_itemId then
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("SciencePopupView"), "name")
                dict:setObject(CCString:create(self.m_itemId), "scienceId")
                LuaController:call("openPopViewInLua", dict)
                break
            end
        end
    else
        if(self.m_buildId ~=0)then
            if self.m_itemId==-1 then
                CCSafeNotificationCenter:call("postNotification", MSG_SCIENCE_CLOSE)
                local dictP = CCDictionary:create()
                local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_VIP_PIC, dictP, "103002")
                PopupViewController:addPopupInView(view)
            else
                if (self.m_parentType == 0) then
                    local mainCityLv = FunBuildController:call("getMainCityLv")
                    -- 大本6级以前，打开使用资源界面加提示手势
                    local showIndex = mainCityLv<6 and 1 or 0
                    local view = Drequire("game.CommonPopup.UseResToolView"):create(self.m_itemId, showIndex)
                    PopupViewController:addPopupInView(view)
                elseif (self.m_parentType == 1) then
                    CCSafeNotificationCenter:call("postNotification", MSG_SCIENCE_CLOSE)
                    local view = Drequire("game.CommonPopup.UseResToolView"):create(self.m_itemId)
                    PopupViewController:addPopupInView(view)
                end
            end
        else
            local view = Drequire("game.CommonPopup.UseResToolView"):create(self.m_itemId)
            PopupViewController:addPopupInView(view)
        end
    end
end

function BuildUpgradeViewLuaCell:onClickSwichBtn()
end

function BuildUpgradeViewLuaCell:onEnter()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))
    registerScriptObserver(self, self.rectCallBack, MSG_BUILD_CELL)
end 

function BuildUpgradeViewLuaCell:onExit()
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
    unregisterScriptObserver(self, MSG_BUILD_CELL)
end 

return BuildUpgradeViewLuaCell