package aserg.gtf.truckfactor;

import java.util.ArrayList;
import java.util.List;

import aserg.gtf.model.authorship.Developer;

public class TFInfo {
	private int tf;
	private int prePruningTf = -1;
	private int totalFiles;
	private float coverage;
	private float coverageBeforeCrossing = Float.NaN;
	private double fractionalTf = Double.NaN;
	private List<Developer> tfDevelopers;
	
	public TFInfo() {
		super();
		this.tfDevelopers = new ArrayList<Developer>();
	}
	public void setTf(int tf) {
		this.tf = tf;
	}
	public void setPrePruningTf(int prePruningTf) {
		this.prePruningTf = prePruningTf;
	}
	public void setTotalFiles(int totalFiles) {
		this.totalFiles = totalFiles;
	}
	public void setCoverage(float coverage) {
		this.coverage = coverage;
	}
	public void setCoverageBeforeCrossing(float coverageBeforeCrossing) {
		this.coverageBeforeCrossing = coverageBeforeCrossing;
	}
	public void setFractionalTf(double fractionalTf) {
		this.fractionalTf = fractionalTf;
	}
	public void addDeveloper(Developer dev){
		tfDevelopers.add(dev);
	}
	
	public int getTf() {
		return tf;
	}
	public int getTotalFiles() {
		return totalFiles;
	}
	public float getCoverage() {
		return coverage;
	}
	public List<Developer> getTfDevelopers() {
		return tfDevelopers;
	}
	@Override
	public String toString() {
		String retStr = String.format("TF = %d (coverage = %.2f%%)\n", tf, coverage*100);
		if (prePruningTf >= 0) {
			retStr += String.format("Pre-pruning TF = %d\n", prePruningTf);
			if (Double.isNaN(fractionalTf)) {
				retStr += "Fractional TF index = N/A (coverage did not cross the threshold)\n";
			} else {
				retStr += String.format(
						"Fractional TF index = %.2f (coverage %.2f%% -> %.2f%%)\n",
						fractionalTf, coverageBeforeCrossing*100, coverage*100);
			}
		}
		retStr += "TF authors (Developer;Files;Percentage):\n";
		for (Developer developer : tfDevelopers) {
			int devFiles = developer.getAuthorshipFiles().size();
			retStr += String.format("%s;%d;%.2f\n",developer.getName(),devFiles,(float)devFiles/totalFiles*100);
		}
		return retStr;
	}
	public String getFormatedInfo(String repository){
		String retStr = String.format("%s;*TF*;%d;%d\n", repository, tf, totalFiles);
		if (prePruningTf >= 0) {
			retStr += String.format("%s;*Pre-pruning TF*;%d\n", repository, prePruningTf);
			if (Double.isNaN(fractionalTf)) {
				retStr += String.format("%s;*Fractional TF index*;N/A\n", repository);
			} else {
				retStr += String.format("%s;*Fractional TF index*;%.2f;%.2f;%.2f\n",
						repository, fractionalTf, coverageBeforeCrossing*100, coverage*100);
			}
		}
		if(Float.isNaN(coverage))
			coverage = 0;
		retStr += String.format("%s;*Coverage*;%.2f;%d\n", repository,  coverage*100, Math.round(totalFiles*coverage));
		
		for (Developer developer : tfDevelopers) {
			int devFiles = developer.getAuthorshipFiles().size();
			retStr += String.format("%s;%s;%.2f;%d\n", repository,  developer.getName(),(float)devFiles/totalFiles*100, devFiles);
		}
		return retStr;
	}
	public String getSimpleFormatedInfo(String repository){
		String retStr = "";
		for (Developer developer : tfDevelopers) {
			int devFiles = developer.getAuthorshipFiles().size();
			retStr += String.format("%s;%s;%.2f;%d**", repository,  developer.getName(),(float)devFiles/totalFiles*100, devFiles);
		}
		return retStr;
	}
	
}
