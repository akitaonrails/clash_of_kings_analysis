local FestivalActivitiesAllyGiftCell = class("FestivalActivitiesAllyGiftCell", cc.TableViewCell)

function FestivalActivitiesAllyGiftCell:create()
    local cell = FestivalActivitiesAllyGiftCell.new()
    Drequire("game.FestivalActivities.FestivalActivitiesAllyGiftCell_v2_ui"):create(cell)
    return cell
end

function FestivalActivitiesAllyGiftCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    self.ui.m_nodeBuff:setVisible(data.allianceBuff ~= nil)
    if data.allianceBuff then
       
        local para3 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", data.actId, "para3") 
        --local para3 =  "650315,1;650315,1;650315,1;650315,1"
        local buffDesc = string.split(para3,";")
        local isRedFunOpen =  CCCommonUtilsForLua:isFunOpenByKey("red_envelope_alliance_show")--
        local text = ""
        if next(data.allianceBuff) ~= nil then
         
           for i, v in ipairs(buffDesc) do
               -- body
               local desc = string.split(v,",")
               if #desc > 1 then
                    local percent = desc[2] == "1" and "%" or ""
                    if i == 1 then
                       self.ui.m_lbDesc1:setString(getLang(desc[1],data.allianceBuff[1]..percent,desc[3] or ""))
                    else
                        text = text .. getLang(desc[1],(data.allianceBuff[i] or 0 )..percent ,desc[3] or "")
                        if i < #buffDesc then
                            text = text .. "\n"
                        end
                    end
               end

            end
           self.ui.m_lbDesc2:setString(text)
           local width = isRedFunOpen and 410 or 580
           self.ui.m_lbDesc2:setDimensions(width,0)
        end
        self.ui.m_btnSend:setVisible(isRedFunOpen)
        return
       
    end
    self.processId = self.data.processId
    self.processNum = self.data.processNum
    self.processMax = self.data.processMax

    local title = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_process", self.processId, "title")
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_process", self.processId, "des")
    self.ui.m_mainTitle:setString(getLang(title))
    self.ui.m_desTitle:setString(getLang(desc))
    self.ui.m_processTitle:setString(CC_CMDITOA(self.processNum) .. "/" .. CC_CMDITOA(self.processMax))


    local _view = Drequire("game.CommonPopup.CommonProgressView").create(self.data.processData, 500)
    if _view then
        _view:setScale(0.8)
        self.ui.m_processNode:removeAllChildren()
        self.ui.m_processNode:addChild(_view)
    end
           
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    local iconPath = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_process", self.processId, "icon")
    local icon = CCLoadSprite:createSprite(iconPath .. ".png")
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)
end
function FestivalActivitiesAllyGiftCell:onClickBtnSend()
    -- body
    self.ui.m_btnSend:setEnabled(true)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.data.actId), "activityId")
    
    CCSafeNotificationCenter:postNotification("FestivalActivitiesAllyGiftCell_popRedPacket",dict)
    
end
function FestivalActivitiesAllyGiftCell:onEnter()
   
end

function FestivalActivitiesAllyGiftCell:onExit()

end


return FestivalActivitiesAllyGiftCell
