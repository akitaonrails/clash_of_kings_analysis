--漫游东大路 捐献
local SuperClass = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI")
local DonateItemSelectUI = class("DonateItemSelectUI", SuperClass)



function DonateItemSelectUI:create(data,ccb)
    local ccbi =  ccb == nil and "game.EastRoad.DonateItemSelectUI_ui" or ccb
    local view = DonateItemSelectUI.new(data,ccb)
    Drequire(ccbi):create(view, 0)
    if view:initView() then return view end
end


function DonateItemSelectUI:refreshText( num )

    if self.data.content  then
        if self.data.contentNum then
            
            local  score = self.data.contentNum *  self.m_curNum
            local num = getLang(self.data.content,score)

            if self.data.buffer then
                -- body
                local bufferScore = math.floor(score *  tonumber(self.data.buffer)) 
                num = getLang(self.data.content,score.. "(+"..bufferScore..")") 
            end
            
           self.ui.m_numinfo:setString(num)
        else
             self.ui.m_numinfo:setString(getLang(self.data.content))
        end
    end 
    if self.data.content1 then
       local param = string.split( self.data.content1,";")
       local name = getLang(CCCommonUtilsForLua:getPropById(tostring(self.data.itemId), "name"))
        self.itmeName = name;
        self.ui.m_lbContent1:setString(getLang(param[1],self.m_curNum * tonumber(param[2]),name))
        self.showNum = self.m_curNum * tonumber(param[2]);
        self.showMaxNum = self.data.maxNum * tonumber(param[2]);
    end

end

function DonateItemSelectUI:onClickBtn2()
    local function done()
        if self.data.okCallBack then
            self.data.okCallBack(self.m_curNum)
         end
    end
    --80000220=您确认要捐献{0}个{1}吗？
    YesNoDialog:show(getLang('80000220', self.showNum, self.itmeName), done)
 end
 
 function DonateItemSelectUI:onClickBtn1()
    local function done()
        if self.data.cancelCallBack then
              self.data.cancelCallBack()
        end

        if  self.data.isSupportMaxBtn  then
           self:onClickBtnMax()
        end

        if self.data.onClickBtnMax then
            -- body
            self.data.onClickBtnMax(self.showMaxNum)
        end
    end
    --80000220=您确认要捐献{0}个{1}吗？

    local sureContent = "80000220"

    if self.data.sureContent then
        -- body
        sureContent = self.data.sureContent
    end
    YesNoDialog:show(getLang(sureContent, self.showMaxNum, self.itmeName), done)
 end



return DonateItemSelectUI
