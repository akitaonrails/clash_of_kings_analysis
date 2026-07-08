-- @Author:fenghaibin 
-- @Date: 2021-08-26
-- @Description: 免费装扮自定义活动 问卷cell

local SkinScaleFreeQustCell = class("SkinScaleFreeQustCell", cc.TableViewCell)

local NODE_NUM = 6
local OPTION_H = 70
function SkinScaleFreeQustCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SkinScaleFreeQustCell.ccbi",0,nil,true,
    {'onClickCehckBox1','onClickCehckBox2','onClickCehckBox3','onClickCehckBox4','onClickCehckBox5','onClickCehckBox6'})
    self:initCell()
end

function SkinScaleFreeQustCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SkinScaleFree.SkinScaleFreeMgr").getInstance()
    end
    return self.m_mgrIns
end

function SkinScaleFreeQustCell:initCell()
    local checkBoxTbl = { }
    for i = 1,NODE_NUM do
        local tmpNode = {
            self.ui['m_optionNode'..i],
            self.ui['m_checkBox'..i],
            self.ui['m_optionTxt'..i],
        }
        table.insert(checkBoxTbl, tmpNode)
    end
    self.m_checkBoxTbl = checkBoxTbl
    self:setSelcetIdx()
end

function SkinScaleFreeQustCell:refreshCell( info, idx )
    self.m_idx = idx
    self.m_info = info
    self.ui.m_pLabelDes:setString(getLang(info.title))
    local infoTbl = string.splitNSep(info.options, '|;')
    local optNum = infoTbl and #infoTbl or 0
    local checkBoxTbl = self.m_checkBoxTbl
    for i = 1,NODE_NUM do
        checkBoxTbl[i][1]:setVisible(i <= optNum)
        if i <= optNum then
            local type = infoTbl[i][1]
            if type == '1' then
                checkBoxTbl[i][3]:setString(getLang(infoTbl[i][2]))
            elseif type == '2' then
                checkBoxTbl[i][3]:setString(getLang(infoTbl[i][2],infoTbl[i][3]))
            elseif type == '3' then
                checkBoxTbl[i][3]:setString(infoTbl[i][2])
            end
        end
    end
    self.m_optNum = optNum
    self.ui.m_rootNode:setPositionY(-OPTION_H * math.floor((NODE_NUM-optNum)/2))
end

function SkinScaleFreeQustCell:setSelcetIdx(opt_idx)
    for k,v in ipairs(self.m_checkBoxTbl) do
        if self.m_optNum and k <= self.m_optNum and opt_idx then
            v[2]:setVisible(k == opt_idx)
            self.m_info.paView.m_selectEvent:emit({self.m_idx+1, tostring(opt_idx)})
        else
            v[2]:setVisible(false)
        end
    end
end

function SkinScaleFreeQustCell:onClickCehckBox1()
    self:setSelcetIdx(1)
end

function SkinScaleFreeQustCell:onClickCehckBox2()
    self:setSelcetIdx(2)
end

function SkinScaleFreeQustCell:onClickCehckBox3()
    self:setSelcetIdx(3)
end

function SkinScaleFreeQustCell:onClickCehckBox4()
    self:setSelcetIdx(4)
end

function SkinScaleFreeQustCell:onClickCehckBox5()
    self:setSelcetIdx(5)
end

function SkinScaleFreeQustCell:onClickCehckBox6()
    self:setSelcetIdx(6)
end

return SkinScaleFreeQustCell