--双bar进度条

local DoubleProgress = class("DoubleProgress")

function DoubleProgress:create(firstBar, secondBar, firstRightValue, maxValue)
    self.firstBar = firstBar
    self.secondBar = secondBar
    self.firstRightValue = firstRightValue
    self.maxValue = maxValue

    self.firstBar:setScaleX(0)
    self.secondBar:setScaleX(0)
end

function DoubleProgress:setProgress(value)
    self.value = value
    if value <= self.firstRightValue then 
        self.firstBar:setScaleX( value / self.firstRightValue )
        self.secondBar:setScaleX(0)
        return
    else
        self.firstBar:setScaleX( 1 )
        if self.value>self.maxValue then 
            self.value = self.maxValue
        end
        self.secondBar:setScaleX( (self.value - self.firstRightValue)/(self.maxValue - self.firstRightValue) )
    end
end

function DoubleProgress:getProgress()
    return self.value or 0
end

return DoubleProgress