--@author:mm
--@date:2017.02.06

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local cc = cc
local CCCommonUtils = CCCommonUtilsForLua
local CCLoadSprite = CCLoadSprite
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local tostring = tostring
local tonumber = tonumber
local ArmedRankController = ArmedRankController
local YesNoDialog = YesNoDialog

--class
local ArmedSkillCell = class("ArmedSkillCell",
    function()
        -- return cc.LayerColor:create()
        return cc.Node:create()
    end
)

--fields
ArmedSkillCell.m_skillImage = nil --CCSafeObject<CCNode> 
ArmedSkillCell.m_skillName = nil --CCSafeObject<CCLabelIF> 
ArmedSkillCell.m_skillDesc = nil --CCSafeObject<CCLabelIF> 
ArmedSkillCell.m_skillLevel = nil --CCSafeObject<CCLabelIF> 
ArmedSkillCell.m_skillRequire = nil --CCSafeObject<CCLabelIF> 
ArmedSkillCell.m_skillPrice = nil --CCSafeObject<CCLabelIF> 
ArmedSkillCell.m_requireBack = nil --CCSafeObject<CCSprite> 
ArmedSkillCell.m_btnLearn = nil --CCSafeObject<CCControlButton> 
ArmedSkillCell.skillId = nil --std:string 
ArmedSkillCell.myDelegate = nil --CCSafeObject<ArmedSkillShopView >  
ArmedSkillCell.m_skillNameNext = nil 
ArmedSkillCell.m_skillDescNext = nil 

--functions
function ArmedSkillCell:create(skId, armedSkillDelegate) --view|string,ArmedSkillShopView*
    local ret = ArmedSkillCell.new()
    if ret and ret:initView(skId, armedSkillDelegate) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedSkillCell:initView(skId, armedSkillDelegate)
    -- Node:init()
    local node = CCBLoadFile("ArmedSkillCell_Lua.ccbi", self)
    if (node == nil) then
        return false
    end

    self.skillId=skId
    self.myDelegate=armedSkillDelegate
    local arc = ArmedRankController:call("getInstance")
    local skillDic = arc:call("getArmedSkillDic") --dict
    local skillInfo = skillDic:objectForKey(self.skillId) --ArmedSkillInfo*
    if (skillInfo ~= nil) then
        self.m_skillName:setString(skillInfo:call("getName"))
        self.m_skillDesc:setString(skillInfo:call("getDesc"))
        -- self.m_skillLevel:setString( "LV." .. skillInfo:call("getLevel") )
        -- self.m_skillRequire:setString(_lang_1("171050", ArmedRankController:call("getArmedLevelName", skillInfo:call("getNeedLevel"))))
        self.m_skillRequire:setString(_lang_1("171050", ArmedRankControllerInLua:getArmedLevelName(skillInfo:call("getNeedLevel"))))
        self.m_skillPrice:setString(tostring(skillInfo:call("getCostValue")))

        local myArmedRank = arc:call("getArmedRankInfo")
        self.m_btnLearn:setEnabled( myArmedRank:call("getArmedHonor") >= skillInfo:call("getCostValue") and myArmedRank:call("getLevel") >= skillInfo:call("getNeedLevel") )
        self.m_skillRequire:setVisible(myArmedRank:call("getLevel") < skillInfo:call("getNeedLevel"))
        self.m_requireBack:setVisible(self.m_skillRequire:isVisible())
        local icon = CCLoadSprite:createSprite(skillInfo:call("getPic"))
        self.m_skillImage:addChild(icon)
        icon:setPosition(cc.p(self.m_skillImage:getContentSize().width/2, self.m_skillImage:getContentSize().height/2))
        self.m_skillRequire:setColor(cc.c3b(205, 30, 30))
        -- 下一等级信息
        local nowSkillId = skillInfo:call("getId")
        local groupId = CCCommonUtilsForLua:getPropByIdGroup("wr_skill",nowSkillId, "group")
        local tempTbl = ArmedRankControllerInLua:getGroupTblById(tostring(groupId))
        self.m_skillNameNext:setString("")
        self.m_skillDescNext:setString("")
        local tempGotTbl = ArmedRankControllerInLua:getGotSkill()
        -- max显示
        if nil ~= tempGotTbl[tostring(nowSkillId)] then 
            self.m_btnLearn:setEnabled(false)
            self.m_skillPrice:setString(getLang("138510"))
            self.m_skillLevel:setString(skillInfo:call("getLevel") .. "/" .. table.getn(tempTbl))
        else
            self.m_skillLevel:setString(tonumber(skillInfo:call("getLevel")) - 1 .. "/" .. table.getn(tempTbl))
            -- 当前等级不为空
            if nil ~= tempTbl[skillInfo:call("getLevel") - 1] then
                local nowLevel = skillInfo:call("getLevel") - 1
                descStr = tempTbl[nowLevel].desc
                value = tempTbl[nowLevel].value
                showDesc = ""
                if nil == value and nil ~= descStr then
                    showDesc = getLang(descStr)
                else
                    showDesc = self:setCellDesc(descStr, string.split(value, "|"))
                end
                self.m_skillDesc:setString(showDesc)
            else
                --当前等级为空 0级特殊处理
                local nextLevel = skillInfo:call("getLevel")
                local descStr = tempTbl[nextLevel].desc
                local value = tempTbl[nextLevel].value
                local showDesc = ""
                if nil == value and nil ~= descStr then
                    showDesc = getLang(descStr)
                else
                    local tempValueTbl = string.split(value, "|")
                    for k,v in pairs(tempValueTbl) do
                        tempValueTbl[k] = 0
                    end
                    showDesc = self:setCellDesc(descStr, tempValueTbl)
                end
                self.m_skillDesc:setString(showDesc)
            end
            --下一等级不为空
            if nil ~= tempTbl[skillInfo:call("getLevel")] then
                self.m_skillNameNext:setString(getLang("115804"))
                local nextLevel = skillInfo:call("getLevel")
                local descStr = tempTbl[nextLevel].desc
                local value = tempTbl[nextLevel].value
                local showDesc = ""
                if nil == value and nil ~= descStr then
                    showDesc = getLang(descStr)
                else
                    showDesc = self:setCellDesc(descStr, string.split(value, "|"))
                end
                self.m_skillDescNext:setString(showDesc)
            end
        end
    end

    return true
end

function ArmedSkillCell:setCellDesc(descStr, tempTbl )
    if #tempTbl == 1 then
        showDesc = getLang(descStr, tempTbl[1])
    elseif #tempTbl == 2 then
        showDesc = getLang(descStr, tempTbl[1], tempTbl[2])
    elseif #tempTbl == 3 then
        showDesc = getLang(descStr, tempTbl[1], tempTbl[2], tempTbl[3])
    elseif #tempTbl == 4 then
        showDesc = getLang(descStr, tempTbl[1], tempTbl[2], tempTbl[3], tempValueTbl[4])
    end
    return showDesc
end

function ArmedSkillCell:onLearnClick(pSender, event)
    local function laFunc()
        self:onSureClick()
    end
    local call = cc.CallFunc:create(laFunc)
    YesNoDialog:call("show", _lang("104919"), call)
end

function ArmedSkillCell:onSureClick()
    if (self.myDelegate ~= nil) then
        self.myDelegate:armedSkillLearn(self.skillId)
    end
end

return ArmedSkillCell


